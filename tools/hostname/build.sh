cp "$ROOT/LICENSE" .
mkdir -p "$DESTDIR$PREFIX/bin"
$CC $CFLAGS "hostname.c" $LDFLAGS -o "$DESTDIR$PREFIX/bin/hostname"
