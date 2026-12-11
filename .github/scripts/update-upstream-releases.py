#!/usr/bin/env python3
"""Check Faraday upstream releases and update the CLI and dispatcher ebuilds."""

import hashlib
import json
import os
import re
from pathlib import Path
from urllib.request import Request, urlopen


ROOT = Path(__file__).resolve().parents[2]
STATE_FILE = ROOT / ".github" / "upstream-release-state.json"
RELEASE_REPOSITORIES = (
    "infobyte/faraday",
    "infobyte/faraday-cli",
    "infobyte/faraday_plugins",
    "infobyte/faraday_burp",
    "infobyte/faraday_agent_dispatcher",
)
PACKAGES = {
    "infobyte/faraday-cli": {
        "category": "app-misc",
        "name": "faraday-cli",
        "pypi_name": "faraday-cli",
    },
    "infobyte/faraday_agent_dispatcher": {
        "category": "dev-python",
        "name": "faraday-agent-dispatcher",
        "pypi_name": "faraday-agent-dispatcher",
    },
}
VERSION_RE = re.compile(r"[0-9]+(?:\.[0-9]+)*\Z")
EBUILD_RE = re.compile(r"(?P<name>.+)-(?P<version>[0-9]+(?:\.[0-9]+)*)\.ebuild\Z")


def fetch_json(url: str, *, github: bool = False) -> dict:
    headers = {"User-Agent": "faraday-overlay-release-tracker"}
    if github:
        headers["Accept"] = "application/vnd.github+json"
        token = os.environ.get("GITHUB_TOKEN")
        if token:
            headers["Authorization"] = f"Bearer {token}"
    request = Request(url, headers=headers)
    with urlopen(request, timeout=60) as response:
        return json.load(response)


def release_version(repository: str) -> tuple[str, tuple[int, ...]]:
    release = fetch_json(f"https://api.github.com/repos/{repository}/releases/latest", github=True)
    tag = release.get("tag_name", "")
    version = tag[1:] if tag.startswith("v") else tag
    if not VERSION_RE.fullmatch(version):
        raise ValueError(f"{repository} has an unsupported release tag: {tag!r}")
    return tag, tuple(int(part) for part in version.split("."))


def ebuilds_for(package_dir: Path, package_name: str) -> list[tuple[tuple[int, ...], Path]]:
    versions = []
    for path in package_dir.glob(f"{package_name}-*.ebuild"):
        match = EBUILD_RE.fullmatch(path.name)
        if match and match.group("name") == package_name:
            versions.append((tuple(int(part) for part in match.group("version").split(".")), path))
    return sorted(versions)


def sdist_for(pypi_name: str, version: str) -> tuple[str, bytes]:
    release = fetch_json(f"https://pypi.org/pypi/{pypi_name}/{version}/json")
    sdists = [item for item in release.get("urls", []) if item.get("packagetype") == "sdist"]
    if len(sdists) != 1:
        raise ValueError(f"Expected one PyPI source archive for {pypi_name} {version}; found {len(sdists)}")
    sdist = sdists[0]
    request = Request(sdist["url"], headers={"User-Agent": "faraday-overlay-release-tracker"})
    with urlopen(request, timeout=120) as response:
        data = response.read()
    return sdist["filename"], data


def manifest_entry(kind: str, filename: str, data: bytes) -> str:
    return (
        f"{kind} {filename} {len(data)} BLAKE2B "
        f"{hashlib.blake2b(data, digest_size=64).hexdigest()} SHA512 {hashlib.sha512(data).hexdigest()}"
    )


def update_package(repository: str, tag: str, version_parts: tuple[int, ...]) -> None:
    package = PACKAGES[repository]
    package_name = package["name"]
    package_dir = ROOT / package["category"] / package_name
    package_dir.mkdir(parents=True, exist_ok=True)
    ebuilds = ebuilds_for(package_dir, package_name)
    if not ebuilds:
        raise FileNotFoundError(f"No ebuild template found in {package_dir}")

    latest_parts, latest_ebuild = ebuilds[-1]
    version = ".".join(str(part) for part in version_parts)
    if version_parts > latest_parts:
        filename, _ = sdist_for(package["pypi_name"], version)
        expected = f"{package_name.replace('-', '_')}-{version}.tar.gz"
        if filename != expected:
            raise ValueError(f"Unexpected PyPI source archive {filename!r}; expected {expected!r}")
        template = latest_ebuild.read_text()
        if "${PV}" not in template or "${WORKDIR}" not in template:
            raise ValueError(f"{latest_ebuild} must use PV-based SRC_URI and S")
        new_ebuild = package_dir / f"{package_name}-{version}.ebuild"
        new_ebuild.write_text(template)
        print(f"Prepared {new_ebuild.relative_to(ROOT)} from release {tag}")
    else:
        print(f"{package_name}: release {tag} is already packaged")

    manifest_path = package_dir / "Manifest"
    lines = set()
    if manifest_path.exists():
        lines.update(
            line
            for line in manifest_path.read_text().splitlines()
            if not line.startswith("EBUILD ")
        )

    for path in sorted(package_dir.glob(f"{package_name}-*.ebuild")):
        lines.add(manifest_entry("EBUILD", path.name, path.read_bytes()))

    existing_distfiles = {
        line.split()[1]
        for line in lines
        if line.startswith("DIST ") and len(line.split()) > 1
    }
    for parts, _ in ebuilds_for(package_dir, package_name):
        current_version = ".".join(str(part) for part in parts)
        expected = f"{package_name.replace('-', '_')}-{current_version}.tar.gz"
        if expected in existing_distfiles:
            continue
        filename, data = sdist_for(package["pypi_name"], current_version)
        if filename != expected:
            raise ValueError(f"Unexpected PyPI source archive {filename!r}; expected {expected!r}")
        lines.add(manifest_entry("DIST", filename, data))

    manifest_path.write_text("\n".join(sorted(lines)) + "\n")


def main() -> None:
    previous_releases = json.loads(STATE_FILE.read_text()) if STATE_FILE.exists() else {}
    releases = {}
    for repository in RELEASE_REPOSITORIES:
        tag, version_parts = release_version(repository)
        releases[repository] = (tag, version_parts)
        print(f"{repository}: latest release {tag}")
        previous_tag = previous_releases.get(repository)
        if previous_tag and previous_tag != tag:
            print(f"::notice title=New upstream release::{repository} published {tag} (previously {previous_tag})")

    for repository, (tag, version_parts) in releases.items():
        if repository in PACKAGES:
            update_package(repository, tag, version_parts)

    current_releases = {repository: tag for repository, (tag, _) in releases.items()}
    if current_releases != previous_releases:
        STATE_FILE.write_text(json.dumps(current_releases, indent=2, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
