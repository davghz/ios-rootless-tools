# file(1) with a statically linked libmagic and its own compiled magic
# database.  The database goes to /var/jb/usr/share/file/magic.mgc (not
# .../share/misc, which belongs to Procursus' libmagic1) and the path is
# compiled into the binary with MAGIC=, so this package can coexist with
# libmagic1 and other packages that need it.
#
# Compiling magic.mgc needs a native file(1) of the same version, so build one
# from a pristine copy of the source before configuring the iOS build.
ver=$(sed -n 's/^VERSION=//p' "$RECIPE/recipe.sh")
host=$ROOT/build/file-host-$ver
if [ ! -x "$host/src/file" ]; then
    rm -rf "$host"
    mkdir -p "$host"
    cp -R "$SRC/." "$host/"
    (
        # Native build: drop the cross compiler and the iOS SDKROOT, or the
        # host file(1) would be an iPhoneOS binary that cannot run here.
        unset CC CXX CFLAGS CXXFLAGS CPPFLAGS LDFLAGS SDKROOT AR RANLIB IPHONEOS_DEPLOYMENT_TARGET
        cd "$host"
        ./configure --disable-shared --disable-bzlib --disable-xzlib \
            --disable-zlib --disable-libseccomp
        make -j"$JOBS"
    )
fi

./configure $CONFIGURE_ARGS --build=x86_64-apple-darwin \
    --disable-bzlib --disable-xzlib --disable-zlib --disable-libseccomp
# Keep the device database away from Procursus' libmagic1: compile our own
# path in.  Override the variable in the Makefile rather than on the command
# line, because the magic/ subdirectory uses MAGIC in its rules.
sed -i '' 's|^MAGIC = .*|MAGIC = /var/jb/usr/share/file/magic|' src/Makefile
make -j"$JOBS" FILE_COMPILE="$host/src/file"

install -m755 src/file "$DESTDIR$PREFIX/bin/"
mkdir -p "$DESTDIR$PREFIX/share/file"
cp magic/magic.mgc "$DESTDIR$PREFIX/share/file/magic.mgc"
