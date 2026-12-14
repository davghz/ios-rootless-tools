# drill from ldns 1.9.2, linked against the static OpenSSL built by
# deps/openssl.  drill is a dig/nslookup replacement; without --with-ssl it
# would build without DNSSEC/TLS, so the dependency is required.
./configure $CONFIGURE_ARGS --build=x86_64-apple-darwin \
    --with-ssl="$DEPS_PREFIX" --with-drill --disable-gost
make -j"$JOBS"
install -m755 drill/drill "$DESTDIR$PREFIX/bin/"
