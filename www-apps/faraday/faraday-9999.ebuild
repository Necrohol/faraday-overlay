# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_11 python3_12 python3_13 )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 git-r3

DESCRIPTION="Open Source Collaborative Penetration Test and Vulnerability Management Platform"
HOMEPAGE="https://www.faradaysec.com https://github.com/infobyte/faraday"

if [[ ${PV} == 9999 ]]; then
	EGIT_REPO_URI="https://github.com/infobyte/faraday.git"
else
	SRC_URI="https://github.com/infobyte/faraday/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	S="${WORKDIR}/faraday-${PV}"
fi

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
RESTRICT="test"

RDEPEND="
	>=dev-python/alembic-1.13[${PYTHON_USEDEP}]
	>=dev-python/apispec-6.3.0[${PYTHON_USEDEP}]
	>=dev-python/autobahn-22.7.1[${PYTHON_USEDEP}]
	dev-python/bcrypt[${PYTHON_USEDEP}]
	>=dev-python/celery-5.4.0[${PYTHON_USEDEP}]
	>=dev-python/click-8.0.1[${PYTHON_USEDEP}]
	dev-python/cryptography[${PYTHON_USEDEP}]
	dev-python/deprecation[${PYTHON_USEDEP}]
	dev-python/distro[${PYTHON_USEDEP}]
	dev-python/elasticsearch[${PYTHON_USEDEP}]
	>=dev-python/faraday-plugins-1.32.0[${PYTHON_USEDEP}]
	<dev-python/faraday-plugins-2.0.0[${PYTHON_USEDEP}]
	dev-python/filedepot[${PYTHON_USEDEP}]
	dev-python/flask[${PYTHON_USEDEP}]
	dev-python/flask-celery-helper[${PYTHON_USEDEP}]
	dev-python/flask-classful[${PYTHON_USEDEP}]
	dev-python/flask-kvsession-fork[${PYTHON_USEDEP}]
	dev-python/flask-limiter[${PYTHON_USEDEP}]
	dev-python/flask-login[${PYTHON_USEDEP}]
	dev-python/flask-mail[${PYTHON_USEDEP}]
	dev-python/flask-security-too[${PYTHON_USEDEP}]
	dev-python/flask-socketio[${PYTHON_USEDEP}]
	dev-python/flask-sqlalchemy[${PYTHON_USEDEP}]
	dev-python/flask-wtf[${PYTHON_USEDEP}]
	dev-python/gevent[${PYTHON_USEDEP}]
	dev-python/jinja2[${PYTHON_USEDEP}]
	dev-python/kombu[${PYTHON_USEDEP}]
	>=dev-python/marshmallow-3.19.0[${PYTHON_USEDEP}]
	dev-python/marshmallow-sqlalchemy[${PYTHON_USEDEP}]
	dev-python/matplotlib[${PYTHON_USEDEP}]
	dev-python/networkx[${PYTHON_USEDEP}]
	dev-python/nplusone[${PYTHON_USEDEP}]
	dev-python/pgcli[${PYTHON_USEDEP}]
	dev-python/pillow[${PYTHON_USEDEP}]
	dev-python/psycopg2[${PYTHON_USEDEP}]
	dev-python/pyjwt[${PYTHON_USEDEP}]
	dev-python/python-dateutil[${PYTHON_USEDEP}]
	dev-python/python-magic[${PYTHON_USEDEP}]
	dev-python/pyyaml[${PYTHON_USEDEP}]
	dev-python/redis[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/service-identity[${PYTHON_USEDEP}]
	dev-python/sqlalchemy[${PYTHON_USEDEP}]
	dev-python/syslog-rfc5424-formatter[${PYTHON_USEDEP}]
	dev-python/tqdm[${PYTHON_USEDEP}]
	dev-python/validators[${PYTHON_USEDEP}]
	dev-python/webargs[${PYTHON_USEDEP}]
	dev-python/werkzeug[${PYTHON_USEDEP}]
	dev-python/wtforms[${PYTHON_USEDEP}]
"
BDEPEND="dev-python/setuptools[${PYTHON_USEDEP}]"

pkg_postinst() {
	einfo "To initialize Faraday:"
	einfo "  faraday-manage initdb"
	einfo "Then start the server:"
	einfo "  faraday-server"
	einfo "See https://github.com/infobyte/faraday/wiki/Install-Guide"
}
