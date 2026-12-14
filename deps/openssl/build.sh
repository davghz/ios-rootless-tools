# libcrypto/libssl for iOS, built from the upstream ios64-cross target.
# The target hard-codes "-arch arm64" in the generated Makefile, so swap the
# slice name there for arm64e before building.  CROSS_TOP/CROSS_SDK are what
# that target uses to find the SDK inside the generated Makefile.
#
# Runtime paths must be device paths: libssl/libcrypto are linked statically
# into drill, and stage.py rejects binaries containing the host build prefix.
# So configure a /var/jb prefix and install into a throwaway DESTDIR; ldns then
# finds the headers and archives in the usual deps prefix.
export CROSS_TOP=$(xcrun --sdk iphoneos --show-sdk-platform-path)/Developer
export CROSS_SDK=$(basename "$SDKROOT")

# OpenSSL embeds the compiler command line in the build info string.  The
# driver's CFLAGS/CPPFLAGS contain host paths (-ffile-prefix-map, -I deps/...),
# which stage.py rejects; Configure only needs CC (it brings the iOS target).
unset CFLAGS CPPFLAGS LDFLAGS

./Configure ios64-cross no-shared no-module no-tests no-legacy no-docs no-filenames \
    --prefix=/var/jb/usr --openssldir=/var/jb/etc/ssl --libdir=/var/jb/usr/lib
if [ "$ARCH" = arm64e ]; then
    perl -pi -e 's/-arch arm64\b/-arch arm64e/g' Makefile
fi
make -j"$JOBS"
stage=$BUILD/openssl-stage
make install_sw DESTDIR="$stage"
mkdir -p "$PREFIX/lib" "$PREFIX/include" "$PREFIX/bin"
cp -R "$stage/var/jb/usr/lib/." "$PREFIX/lib/"
cp -R "$stage/var/jb/usr/include/." "$PREFIX/include/"
