PKG=fd
VERSION=10.5.2
DESCRIPTION="Fast find alternative written in Rust"
HOMEPAGE=https://github.com/sharkdp/fd
UPSTREAM=https://github.com/sharkdp/fd
LICENSE="MIT OR Apache-2.0"
LICENSE_FILES=(LICENSE-MIT LICENSE-APACHE)
SOURCES=(
    "https://github.com/sharkdp/fd/archive/refs/tags/v10.5.2.tar.gz 8991b6504cac33c00528050622dfe3f2a0db1be1a6faf99f69b46d1a8f737dc5"
)
ARCHS="arm64 arm64e"
CONFLICTS="fd, fd-find"
REPLACES="fd, fd-find"
PROVIDES="fd (= $VERSION), fd-find (= $VERSION)"
