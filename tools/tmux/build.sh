# tmux 3.5a against the static libevent and ncurses built by deps/.
# patches/0001-ios-system-and-getopt.patch supplies system(3) for lock-command
# (iOS marks it unavailable) and fixes the getopt declarations in compat.h.
# compat/libproc.h supplies the <libproc.h> the iOS SDK omits.
compat=$BUILD/compat
mkdir -p "$compat"
cp -R "$RECIPE/compat/." "$compat/"
export CPPFLAGS="$CPPFLAGS -I$compat"

args=
for arg in $CONFIGURE_ARGS; do
    # tmux/htop read --enable-static as "link the program statically", which
    # macOS/iOS libSystem does not support; the dependencies are static
    # archives already, so drop it.
    [ "$arg" = --enable-static ] || args="$args $arg"
done
./configure $args --build=x86_64-apple-darwin \
    --sysconfdir=/var/jb/etc \
    --with-TERM=screen-256color --disable-utf8proc
make -j"$JOBS"
install -m755 tmux "$DESTDIR$PREFIX/bin/"
