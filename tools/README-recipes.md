# Recipe interface

Make discovers tools/NAME/recipe.sh. Use Bash assignments only in recipe.sh.
Example for an upstream tool (replace the URL and digest).

    PKG=example
    VERSION=1.0
    REVISION=1
    DESCRIPTION="Example utility"
    SECTION=Utilities
    HOMEPAGE=https://example.org
    UPSTREAM=$HOMEPAGE
    LICENSE=MIT
    LICENSE_FILES=(LICENSE)
    SOURCES=("https://example.org/source.tar.gz sha256")
    ARCHS="arm64 arm64e"
    DEPENDS="ncurses-term"
    CONFLICTS=example
    REPLACES=example
    PROVIDES="example (= $VERSION)"
    BUILD_DEPS=(ncurses)
    ENTITLEMENTS=""

REVISION, ARCHS and SECTION default as shown. Relationship fields, BUILD_DEPS
and ENTITLEMENTS are optional. ENTITLEMENTS is relative to the recipe.
Use ARCHS=arm64 for stable Rust. Sources are extracted with one enclosing
directory removed into SRC, subsequent archives into SRC/source2 etc.
With SOURCES=() the recipe directory is copied to SRC. LICENSE_FILES are
relative to SRC. patches/*.patch apply in lexical order with -p1.

The driver executes build.sh with Bash in SRC per slice. Install under
"$DESTDIR$PREFIX/bin" etc. Environment includes ROOT, RECIPE (absolute directory),
ARCH, SRC, BUILD, DESTDIR, JOBS, JBROOT=/var/jb, PREFIX=/var/jb/usr, SDKROOT,
MACOS_SDK, IPHONEOS_DEPLOYMENT_TARGET=15.0, DEPS_PREFIX, CC, CXX (both include
target and sysroot), CFLAGS, CPPFLAGS, CXXFLAGS, LDFLAGS, AR, RANLIB,
CONFIG_SITE, CONFIGURE_ARGS (cross host/build, --prefix=$PREFIX, static only),
CARGO="rustup run 1.95.0 cargo", CARGO_TARGET=aarch64-apple-ios.
Optional post_stage.sh runs once with merged DESTDIR before signing.
Use identical nonbinary files and symlink targets across architectures.

deps/NAME uses the same layout. PREFIX is then DEPS_PREFIX and DESTDIR is empty.
Install static libraries directly there. Shared deps are cached per architecture.
Use /var/jb/bin/sh on device. Point ncurses at /var/jb/usr/share/terminfo
owned by ncurses-term. Give file a private magic database to avoid libmagic1.
