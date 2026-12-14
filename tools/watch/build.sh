cp "$ROOT/LICENSE" .
mkdir -p "$DESTDIR$PREFIX/bin"
$CC $CFLAGS "watch.c" $LDFLAGS -o "$DESTDIR$PREFIX/bin/watch"
