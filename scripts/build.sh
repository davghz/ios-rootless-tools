#!/bin/bash
set -eo pipefail
ROOT=$PWD
RECIPE=$ROOT/$1
name=${1##*/}
ARCHS="arm64 arm64e"
REVISION=1
SECTION=Utilities
SOURCES=()
BUILD_DEPS=()
source "$RECIPE/recipe.sh"
: "${PKG:?}" "${VERSION:?}" "${DESCRIPTION:?}" "${LICENSE:?}" "${UPSTREAM:?}" "${HOMEPAGE:?}"
SDKROOT=$(xcrun --sdk iphoneos --show-sdk-path)
MACOS_SDK=$(xcrun --sdk macosx --show-sdk-path)
JOBS=${JOBS:-$(sysctl -n hw.ncpu)}
cache=$ROOT/build/cache
mkdir -p "$cache" out
fetch() (
    read -r url digest <<< "$1"
    file=$cache/${url##*/}
    tmp=$file.tmp.$$
    trap 'rm -f "$tmp"' EXIT
    if [ ! -f "$file" ]; then
        curl -fLsS --retry 3 "$url" -o "$tmp"
        check=$tmp
    else
        check=$file
    fi
    [ "$(shasum -a 256 "$check" | cut -d' ' -f1)" = "$digest" ] ||
        { echo "Bad checksum for $url" >&2; exit 1; }
    if [ "$check" = "$tmp" ]; then mv "$tmp" "$file"; fi
    mkdir -p "$2"
    tar -xf "$file" --strip-components=1 -C "$2"
)
run_recipe() {
    env -i HOME="$HOME" PATH="$PATH" TMPDIR="${TMPDIR:-/tmp}" LC_ALL=C \
        ROOT="$ROOT" RECIPE="$RECIPE" ARCH="$ARCH" SRC="$SRC" BUILD="$BUILD" \
        DESTDIR="$DESTDIR" JOBS="$JOBS" JBROOT=/var/jb PREFIX="$PREFIX" \
        SDKROOT="$SDKROOT" MACOS_SDK="$MACOS_SDK" IPHONEOS_DEPLOYMENT_TARGET=15.0 \
        DEPS_PREFIX="$DEPS_PREFIX" CC="clang $target" CXX="clang++ $target" \
        CFLAGS="$flags" CXXFLAGS="$flags" CPPFLAGS="-I$DEPS_PREFIX/include" \
        LDFLAGS="-L$DEPS_PREFIX/lib -Wl,-dead_strip" AR="$(xcrun -f ar)" RANLIB="$(xcrun -f ranlib)" \
        PKG_CONFIG_LIBDIR="$DEPS_PREFIX/lib/pkgconfig" CONFIG_SITE="$ROOT/scripts/config.site" \
        CONFIGURE_ARGS="--host=aarch64-apple-darwin --build=arm64-apple-darwin$(uname -r) --prefix=$PREFIX --disable-shared --enable-static" \
        CARGO="rustup run 1.95.0 cargo" CARGO_TARGET=aarch64-apple-ios \
        /bin/bash -eo pipefail "$RECIPE/$1"
}
stages=()
for ARCH in ${2:-${IOS_ARCHS:-${ARCHS[*]}}}; do
    case "$ARCH" in arm64|arm64e) ;; *) exit 2;; esac
    DEPS_PREFIX=$ROOT/build/deps/$ARCH/prefix
    mkdir -p "$DEPS_PREFIX/lib" "$DEPS_PREFIX/include"
    for dep in "${BUILD_DEPS[@]}"; do bash scripts/build.sh "deps/$dep" "$ARCH"; done
    BUILD=$ROOT/build/$name/$ARCH
    DESTDIR=$BUILD/stage
    PREFIX=/var/jb/usr
    if [[ $1 == deps/* ]]; then
        stamp=$DEPS_PREFIX/.$name-$VERSION-$REVISION
        while ! mkdir "$DEPS_PREFIX/.lock" 2>/dev/null; do sleep 1; done
        trap 'rmdir "$DEPS_PREFIX/.lock"' EXIT
        if [ -f "$stamp" ]; then exit 0; fi
        PREFIX=$DEPS_PREFIX
        DESTDIR=
    fi
    SRC=$BUILD/src
    rm -rf "$BUILD"
    mkdir -p "$SRC" "$DESTDIR$PREFIX/bin"
    if [ ${#SOURCES[@]} = 0 ]; then cp -R "$RECIPE/." "$SRC/"; fi
    i=1
    for source in "${SOURCES[@]}"; do
        dest=$SRC
        if ((i>1)); then dest=$SRC/source$i; fi
        fetch "$source" "$dest"
        i=$((i+1))
    done
    for patchfile in "$RECIPE"/patches/*.patch; do
        if [ -f "$patchfile" ]; then patch -d "$SRC" -p1 < "$patchfile"; fi
    done
    target="-target $ARCH-apple-ios15.0 -isysroot $SDKROOT"
    flags="-Os -Werror=unguarded-availability-new -ffile-prefix-map=$ROOT=."
    (cd "$SRC"; run_recipe build.sh)
    if [[ $1 == deps/* ]]; then touch "$stamp"; exit 0; fi
    stages+=("$DESTDIR")
done
DESTDIR=$ROOT/build/$name/merged
python3 scripts/stage.py merge "$DESTDIR" "${stages[@]}"
if [ -f "$RECIPE/post_stage.sh" ]; then run_recipe post_stage.sh; fi
id=com.davghz.tools.$PKG
doc=$DESTDIR$PREFIX/share/doc/$id
mkdir -p "$doc"
{
    echo "$UPSTREAM ($LICENSE)"
    for f in "${LICENSE_FILES[@]}"; do cat "$SRC/$f"; echo; done
} > "$doc/copyright"
python3 scripts/stage.py sign "$DESTDIR" "${ENTITLEMENTS:+$RECIPE/$ENTITLEMENTS}" "$SDKROOT" "${DEPENDS:-}"
size=$(du -sk "$DESTDIR" | cut -f1)
mkdir -p "$DESTDIR/DEBIAN"
cat > "$DESTDIR/DEBIAN/control" <<CONTROL
Package: $id
Version: $VERSION-$REVISION
Architecture: iphoneos-arm64
Maintainer: davghz <davghz@users.noreply.github.com>
Section: $SECTION
Priority: optional
Homepage: $HOMEPAGE
Installed-Size: $size
Description: $DESCRIPTION
Depends: firmware (>= 15.0)${DEPENDS:+, $DEPENDS}
CONTROL
for key in Conflicts Replaces Provides; do
    var=$(echo "$key" | tr a-z A-Z)
    if [ -n "${!var}" ]; then echo "$key: ${!var}" >> "$DESTDIR/DEBIAN/control"; fi
done
dpkg-deb --root-owner-group -Zxz --build "$DESTDIR" "out/${id}_${VERSION}-${REVISION}_iphoneos-arm64.deb"
