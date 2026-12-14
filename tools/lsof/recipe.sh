PKG=lsof
VERSION=4.99.7
DESCRIPTION="List open files"
HOMEPAGE=https://github.com/lsof-org/lsof
UPSTREAM=$HOMEPAGE
LICENSE="lsof"
LICENSE_FILES=(COPYING)
SOURCES=(
    "https://github.com/lsof-org/lsof/releases/download/4.99.7/lsof-4.99.7.tar.gz 4a10391aab0b8ce1f539e82a1966693b2a6cf225972a6504ebb7ec4fa71675de"
)
CONFLICTS=$PKG
REPLACES=$PKG
PROVIDES="$PKG (= $VERSION)"
