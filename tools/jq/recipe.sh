PKG=jq
VERSION=1.8.2
DESCRIPTION="JSON query processor"
HOMEPAGE=https://jqlang.org
UPSTREAM=$HOMEPAGE
LICENSE="MIT AND CC-BY-3.0 AND BSD-2-Clause"
LICENSE_FILES=(COPYING vendor/oniguruma/COPYING)
SOURCES=(
    "https://github.com/jqlang/jq/releases/download/jq-1.8.2/jq-1.8.2.tar.gz 71b8d6e8f5fe81f6c6d0d110e3892251f6ce76ed095abd315e26e6e1193af3af"
)
CONFLICTS=$PKG
REPLACES=$PKG
PROVIDES="$PKG (= $VERSION)"
