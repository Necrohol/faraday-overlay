EAPI=8

PYTHON_COMPAT=( python3_11 python3_12 python3_13 )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 git-r3

DESCRIPTION="Faraday CLI for automating security workflows"
HOMEPAGE="https://github.com/infobyte/faraday-cli"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/infobyte/faraday-cli.git"
else
	SRC_URI="https://files.pythonhosted.org/packages/source/f/faraday_cli/faraday_cli-${PV}.tar.gz"
	S="${WORKDIR}/faraday_cli-${PV}"
fi

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="test"

RDEPEND="
	>=dev-python/faraday-plugins-1.32.0[${PYTHON_USEDEP}]
	>=dev-python/click-8.0.1[${PYTHON_USEDEP}]
	>=dev-python/colorama-0.4.4[${PYTHON_USEDEP}]
	>=dev-python/jsonschema-3.2.0[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-5.4.1[${PYTHON_USEDEP}]
	>=dev-python/simple-rest-client-1.0.8[${PYTHON_USEDEP}]
	>=dev-python/tabulate-0.8.9[${PYTHON_USEDEP}]
	>=dev-python/validators-0.18.2[${PYTHON_USEDEP}]
	>=dev-python/spinners-0.0.24[${PYTHON_USEDEP}]
	>=dev-python/termcolor-1.1.0[${PYTHON_USEDEP}]
	>=dev-python/cmd2-3.2.0[${PYTHON_USEDEP}]
	<dev-python/cmd2-4.0.0[${PYTHON_USEDEP}]
	>=dev-python/log-symbols-0.0.14[${PYTHON_USEDEP}]
	>=dev-python/arrow-1.1.0[${PYTHON_USEDEP}]
	>=dev-python/py-sneakers-1.0.1[${PYTHON_USEDEP}]
	>=dev-python/luddite-1.0.2[${PYTHON_USEDEP}]
	>=dev-python/packaging-21.3[${PYTHON_USEDEP}]
	>=dev-python/httpx-0.24.0[${PYTHON_USEDEP}]
	>=dev-python/requests-2.25.0[${PYTHON_USEDEP}]
"
DEPEND="${RDEPEND}"
