cp "$ROOT/LICENSE" .
mkdir -p "$DESTDIR$PREFIX/bin"
$CC $CFLAGS "$ROOT/tools/pgrep/process.c" $LDFLAGS -o "$DESTDIR$PREFIX/bin/pidof"
