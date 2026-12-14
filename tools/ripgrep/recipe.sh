PKG=ripgrep
VERSION=16.0.0
DESCRIPTION="Recursive search tool written in Rust"
HOMEPAGE=https://github.com/BurntSushi/ripgrep
UPSTREAM=https://github.com/BurntSushi/ripgrep
LICENSE="MIT OR Unlicense"
LICENSE_FILES=(LICENSE-MIT UNLICENSE)
SOURCES=(
    "https://github.com/BurntSushi/ripgrep/archive/refs/tags/16.0.0.tar.gz 17e7a1a0db80ed9618a0963c7ae4aecb8fce25c70cf7ebed514daf2b38a0d153"
)
ARCHS="arm64 arm64e"
CONFLICTS=ripgrep
REPLACES=ripgrep
PROVIDES="ripgrep (= $VERSION)"
