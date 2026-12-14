PKG=openssl
VERSION=3.5.10
DESCRIPTION="OpenSSL static libraries for drill"
HOMEPAGE=https://www.openssl.org
UPSTREAM=https://github.com/openssl/openssl
LICENSE=Apache-2.0
LICENSE_FILES=(LICENSE.txt)
SOURCES=(
    "https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz 809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03"
)
ARCHS="arm64 arm64e"
