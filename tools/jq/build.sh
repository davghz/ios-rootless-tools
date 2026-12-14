./configure $CONFIGURE_ARGS --with-oniguruma=builtin --disable-docs --disable-maintainer-mode
echo '#define JQ_CONFIG "--with-oniguruma=builtin --disable-shared --enable-static"' > src/config_opts.inc
make -j"$JOBS"
install -m755 jq "$DESTDIR$PREFIX/bin/"
