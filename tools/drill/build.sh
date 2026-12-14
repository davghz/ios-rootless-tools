# drill from ldns 1.9.2, linked against the static OpenSSL built by
# deps/openssl.  drill is a dig/nslookup replacement; OpenSSL provides the
# DNSSEC crypto.  --sysconfdir puts the trust-anchor default at
# /var/jb/etc/unbound/root.key, matching the rootless layout.
./configure $CONFIGURE_ARGS --build=x86_64-apple-darwin \
    --sysconfdir=/var/jb/etc \
    --with-ssl="$DEPS_PREFIX" --with-drill --disable-gost
make -j"$JOBS"
install -m755 drill/drill "$DESTDIR$PREFIX/bin/"
