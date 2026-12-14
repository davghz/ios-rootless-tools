# Static libevent_core/libevent_extra for tmux (no TLS, no test programs).
./configure $CONFIGURE_ARGS \
    --build=x86_64-apple-darwin \
    --disable-openssl --disable-libevent-regress --disable-samples
make -j"$JOBS"
make install
