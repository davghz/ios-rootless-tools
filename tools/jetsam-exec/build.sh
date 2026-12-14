cp "$ROOT/LICENSE" .
mkdir -p "$DESTDIR$PREFIX/libexec"
$CC $CFLAGS "jetsam-exec.c" $LDFLAGS -o "$DESTDIR$PREFIX/libexec/jetsam-exec"
