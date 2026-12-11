EAPI=8

DESCRIPTION="Faraday integration extension for Burp Suite"
HOMEPAGE="https://github.com/infobyte/faraday_burp"
SRC_URI="https://github.com/infobyte/faraday_burp/releases/download/v${PV}/faraday-burp-v${PV}.jar"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="mirror"

RDEPEND="net-proxy/burpsuite::pentoo"

src_unpack() {
	cp "${DISTDIR}/${A}" "${WORKDIR}/${A}" || die
}

src_install() {
	insinto /usr/share/faraday_burp
	newins "${WORKDIR}/${A}" "${A}"
}

pkg_postinst() {
	einfo "Load the extension in Burp Suite from:"
	einfo "  /usr/share/faraday_burp/${A}"
	einfo "The extension requires Faraday Server 5.1.0 or newer."
}
