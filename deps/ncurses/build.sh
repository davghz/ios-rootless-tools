# Static wide-character ncurses for tmux and htop.
#
# ncurses assumes every Darwin has <sys/ttydev.h>; the iOS SDK does not ship it,
# so restore the generic termios B* constants for the iOS SDK (the same change
# Procursus makes).  The terminfo search path points at the rootless database
# owned by the Procursus ncurses-term package; libtinfo keeps a few entries as
# a fallback so the binaries still start if that package is missing.
perl -pi -e 's/defined\(__APPLE__\)\)/defined(__APPLE__) \&\& !defined(__ENVIRONMENT_IPHONE_OS_VERSION_MIN_REQUIRED__))/' \
    ncurses/tinfo/lib_baudrate.c

# The cross build uses a native compiler for build-time helpers.  The driver
# exports SDKROOT for the iOS SDK; unset it so that native cc/clang produces
# macOS binaries instead of un-runnable iPhoneOS ones.
unset SDKROOT IPHONEOS_DEPLOYMENT_TARGET

./configure $CONFIGURE_ARGS \
    --without-shared --with-normal --without-debug --without-ada \
    --without-progs --without-tests --without-manpages \
    --with-default-terminfo-dir=/var/jb/usr/share/terminfo \
    --with-terminfo-dirs=/var/jb/usr/share/terminfo \
    --disable-db-install --with-termlib --enable-pc-files \
    --with-pkg-config-libdir="$PREFIX/lib/pkgconfig"

make -j"$JOBS"
make install
