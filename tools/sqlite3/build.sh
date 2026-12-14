bin=$DESTDIR$PREFIX/bin
$CC $CFLAGS -DSQLITE_ENABLE_FTS5 -DSQLITE_ENABLE_RTREE -DSQLITE_ENABLE_COLUMN_METADATA \
    -DSQLITE_ENABLE_MATH_FUNCTIONS -DSQLITE_ENABLE_DBSTAT_VTAB -DSQLITE_ENABLE_SESSION \
    -DSQLITE_ENABLE_PREUPDATE_HOOK -c sqlite3.c
$CC $CFLAGS -I. -Isource2/ext/misc source2/tool/sqldiff.c sqlite3.o $LDFLAGS -o "$bin/sqldiff"
$CC $CFLAGS -DHAVE_LINENOISE=1 -Isource3 -include "$RECIPE/rootless.h" -c shell.c
$CC $CFLAGS shell.o sqlite3.o source3/linenoise.c "$RECIPE/rootless.c" $LDFLAGS -o "$bin/sqlite3"
