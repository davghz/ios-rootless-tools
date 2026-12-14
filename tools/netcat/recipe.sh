PKG=netcat
VERSION=4.4.1
DESCRIPTION="OpenBSD nc with LibreSSL"
HOMEPAGE=https://www.libressl.org
UPSTREAM=$HOMEPAGE
LICENSE="BSD-3-Clause AND ISC AND OpenSSL"
LICENSE_FILES=(COPYING nc-notices)
SOURCES=(
    "https://cdn.openbsd.org/pub/OpenBSD/LibreSSL/libressl-4.4.1.tar.gz 290cdf1b53c086255dc302f118b98602a444e9ae6d11e9bfdd8c9b1b60aa3a22"
)
CONFLICTS=$PKG
REPLACES=$PKG
PROVIDES="$PKG (= $VERSION)"
