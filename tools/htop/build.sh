# htop 3.4.1 against the static ncurses built by deps/ncurses.
# patches/0001-ios-io-kit.patch compiles the IOKit disk-IO and battery readers
# out on iOS (the SDK has no IOKit/ps or IOKit/storage headers and no matching
# symbols); compat/ supplies libproc.h and net/route.h.
compat=$BUILD/compat
mkdir -p "$compat"
cp -R "$RECIPE/compat/." "$compat/"
export CPPFLAGS="$CPPFLAGS -DHT_IOS -I$compat"

args=
for arg in $CONFIGURE_ARGS; do
    # tmux/htop read --enable-static as "link the program statically", which
    # macOS/iOS libSystem does not support; the dependencies are static
    # archives already, so drop it.
    [ "$arg" = --enable-static ] || args="$args $arg"
done
./configure $args --build=x86_64-apple-darwin --sysconfdir=/var/jb/etc \
    --disable-hwloc --disable-sensors --disable-systemd --disable-delayacct
# The iOS port stubs these out; do not drag in the frameworks.
perl -pi -e 's/ -framework IOKit -framework CoreFoundation//g' Makefile
make -j"$JOBS"
install -m755 htop "$DESTDIR$PREFIX/bin/"
