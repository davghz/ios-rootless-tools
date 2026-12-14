PKG=sqlite3
VERSION=3.55.0
DESCRIPTION="SQLite shell and sqldiff with linenoise"
HOMEPAGE=https://sqlite.org
UPSTREAM=$HOMEPAGE
LICENSE="blessing AND BSD-2-Clause"
LICENSE_FILES=(source2/LICENSE.md source3/LICENSE)
SOURCES=(
    "https://sqlite.org/2026/sqlite-amalgamation-3550000.zip c3408626159420e3096ff78825648787eb92e3e1250ecbae1ea096cfeb1fd782"
    "https://sqlite.org/2026/sqlite-src-3550000.zip 253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
    "https://codeload.github.com/antirez/linenoise/tar.gz/a473823d74b93eab2ba83480df16ed37617493f2 3db03aba739bc96f3da3133b9615ccc43246ba2c3628b403b00a470abd3b6a8d"
)
CONFLICTS=$PKG
REPLACES=$PKG
PROVIDES="$PKG (= $VERSION)"
