mkdir -p apps/nc/compat/arpa
cp "$MACOS_SDK/usr/include/arpa/telnet.h" apps/nc/compat/arpa/
./configure $CONFIGURE_ARGS --enable-nc --disable-tests --disable-asm
make -j"$JOBS"
install -m755 apps/nc/nc "$DESTDIR$PREFIX/bin/"
ln -s nc "$DESTDIR$PREFIX/bin/netcat"
for file in apps/nc/*.[ch] apps/nc/compat/socket.c apps/nc/compat/sys/socket.h; do
    awk '/Copyright/{copy=1} copy{print} copy && /\*\//{exit}' "$file"
done > nc-notices
