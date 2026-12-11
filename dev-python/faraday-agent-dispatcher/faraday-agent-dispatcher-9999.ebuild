EAPI=8

PYTHON_COMPAT=( python3_11 python3_12 python3_13 )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 git-r3

DESCRIPTION="Faraday agent dispatcher to communicate an agent to Faraday"
HOMEPAGE="https://github.com/infobyte/faraday_agent_dispatcher"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/infobyte/faraday_agent_dispatcher.git"
else
	SRC_URI="https://files.pythonhosted.org/packages/source/f/faraday_agent_dispatcher/faraday_agent_dispatcher-${PV}.tar.gz"
	S="${WORKDIR}/faraday_agent_dispatcher-${PV}"
fi

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="test"

BDEPEND="
	dev-python/pytest-runner[${PYTHON_USEDEP}]
	dev-python/setuptools-scm[${PYTHON_USEDEP}]
"
RDEPEND="
	>=dev-python/click-7.0[${PYTHON_USEDEP}]
	dev-python/websockets[${PYTHON_USEDEP}]
	dev-python/aiohttp[${PYTHON_USEDEP}]
	dev-python/syslog-rfc5424-formatter[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/itsdangerous[${PYTHON_USEDEP}]
	>=dev-python/faraday-plugins-1.26.0[${PYTHON_USEDEP}]
	dev-python/python-owasp-zap-v2_4[${PYTHON_USEDEP}]
	dev-python/python-gvm[${PYTHON_USEDEP}]
	>=dev-python/faraday-agent-parameters-types-1.9.0[${PYTHON_USEDEP}]
	dev-python/pyyaml[${PYTHON_USEDEP}]
	dev-python/psutil[${PYTHON_USEDEP}]
	dev-python/pytenable[${PYTHON_USEDEP}]
	=dev-python/python-socketio-5.8.0[${PYTHON_USEDEP}]
	dev-python/requests-ratelimiter[${PYTHON_USEDEP}]
"
DEPEND="${RDEPEND}"
