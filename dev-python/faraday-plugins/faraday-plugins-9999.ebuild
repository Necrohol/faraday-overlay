EAPI=8

PYTHON_COMPAT=( python3_11 python3_12 python3_13 )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 git-r3

DESCRIPTION="Faraday plugins package"
HOMEPAGE="https://github.com/infobyte/faraday_plugins"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/infobyte/faraday_plugins.git"
else
	SRC_URI="https://files.pythonhosted.org/packages/source/f/faraday_plugins/faraday_plugins-${PV}.tar.gz"
	S="${WORKDIR}/faraday_plugins-${PV}"
fi

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="test"

RDEPEND="
	dev-python/click[${PYTHON_USEDEP}]
	dev-python/simplejson[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/lxml[${PYTHON_USEDEP}]
	dev-python/html2text[${PYTHON_USEDEP}]
	dev-python/beautifulsoup4[${PYTHON_USEDEP}]
	dev-python/pytz[${PYTHON_USEDEP}]
	dev-python/python-dateutil[${PYTHON_USEDEP}]
	dev-python/colorama[${PYTHON_USEDEP}]
	dev-python/tabulate[${PYTHON_USEDEP}]
	dev-python/packaging[${PYTHON_USEDEP}]
	dev-python/markdown[${PYTHON_USEDEP}]
	dev-python/tldextract[${PYTHON_USEDEP}]
	dev-python/pandas[${PYTHON_USEDEP}]
"
DEPEND="${RDEPEND}"
