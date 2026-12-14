PKG=file
VERSION=5.46
DESCRIPTION="File type identifier with static libmagic and a private magic database"
HOMEPAGE=https://www.darwinsys.com/file/
UPSTREAM=https://astron.com/pub/file/
LICENSE=BSD-2-Clause
LICENSE_FILES=(COPYING)
SOURCES=(
    "https://astron.com/pub/file/file-5.46.tar.gz c9cc77c7c560c543135edc555af609d5619dbef011997e988ce40a3d75d86088"
)
ARCHS="arm64 arm64e"
CONFLICTS=file
REPLACES=file
PROVIDES="file (= $VERSION)"
