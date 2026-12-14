PKG=drill
VERSION=1.9.2
DESCRIPTION="DNS lookup and debugging tool (ldns) with static OpenSSL"
HOMEPAGE=https://www.nlnetlabs.nl/projects/ldns/about/
UPSTREAM=https://www.nlnetlabs.nl/projects/ldns/about/
LICENSE=BSD-3-Clause
LICENSE_FILES=(LICENSE)
SOURCES=(
    "https://www.nlnetlabs.nl/downloads/ldns/ldns-1.9.2.tar.gz b524fa21994b6e834200ceb8c27f1b84bda5982fe35706f058196c079db94d5d"
)
ARCHS="arm64 arm64e"
BUILD_DEPS=(openssl)
DEPENDS="ca-certificates"
CONFLICTS="ldnsutils, drill"
REPLACES="ldnsutils, drill"
PROVIDES="drill (= $VERSION)"
