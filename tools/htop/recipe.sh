PKG=htop
VERSION=3.4.1
DESCRIPTION="Interactive process viewer with static ncurses"
HOMEPAGE=https://htop.dev
UPSTREAM=https://github.com/htop-dev/htop
LICENSE=GPL-2.0-or-later
LICENSE_FILES=(COPYING)
SOURCES=(
    "https://github.com/htop-dev/htop/releases/download/3.4.1/htop-3.4.1.tar.xz 904f7d4580fc11cffc7e0f06895a4789e0c1c054435752c151e812fead9f6220"
)
ARCHS="arm64 arm64e"
BUILD_DEPS=(ncurses)
DEPENDS="ncurses-term"
CONFLICTS=htop
REPLACES=htop
PROVIDES="htop (= $VERSION)"
