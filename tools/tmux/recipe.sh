PKG=tmux
VERSION=3.5a
REVISION=2
DESCRIPTION="Terminal multiplexer with static libevent and ncurses"
HOMEPAGE=https://github.com/tmux/tmux
UPSTREAM=https://github.com/tmux/tmux
LICENSE=ISC
LICENSE_FILES=(COPYING)
SOURCES=(
    "https://github.com/tmux/tmux/releases/download/3.5a/tmux-3.5a.tar.gz 16216bd0877170dfcc64157085ba9013610b12b082548c7c9542cc0103198951"
)
ARCHS="arm64 arm64e"
BUILD_DEPS=(libevent ncurses)
DEPENDS="ncurses-term"
CONFLICTS=tmux
REPLACES=tmux
PROVIDES="tmux (= $VERSION)"
