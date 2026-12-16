#!/var/jb/bin/sh
# Run with the usr directory from an extracted package set. Never install a package.
set -eu
prefix=${1:?Pass the extracted var/jb/usr directory}
prefix=$(cd "$prefix" && pwd -P)
b=$prefix/bin
tmp=$(mktemp -d "${TMPDIR:-/var/jb/tmp}/rootless-check.XXXXXXXX")
child=
cleanup() {
    if [ -n "$child" ]; then
        kill "$child" 2>/dev/null || :
        wait "$child" 2>/dev/null || :
    fi
    rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
cd "$tmp"
export LC_ALL=C HOME="$tmp"
ok() { printf 'ok %s\n' "$1"; }

# Scope process selection to one child. Signal 0 is a permission check.
sleep 30 & child=$!
test "$("$b/pgrep" -P "$$" -x sleep)" = "$child"
ok pgrep
"$b/pkill" -0 -P "$$" -x sleep
ok pkill
"$b/pidof" sleep | grep -qw "$child"
ok pidof
kill "$child" 2>/dev/null || :
wait "$child" 2>/dev/null || :
child=

test -n "$("$b/hostname")"
ok hostname
# Check the CLI entry point without changing a memory limit.
status=0
"$prefix/libexec/jetsam-exec" >usage 2>&1 || status=$?
test "$status" = 2 && grep -q 'usage: jetsam-exec' usage || exit 1
ok jetsam-exec
status=0
"$b/watch" -ten 0.1 'echo done; exit 7' >watched || status=$?
test "$status" = 7
test "$(cat watched)" = done
ok watch

test "$("$b/jq" -n '6 * 7')" = 42
ok jq
"$b/sqlite3" one.db 'CREATE TABLE t(n INTEGER); INSERT INTO t VALUES(42);'
test "$("$b/sqlite3" one.db 'SELECT n FROM t;')" = 42
cp one.db two.db
"$b/sqldiff" one.db two.db >db.diff
test ! -s db.diff
ok sqlite3

# Local help and version checks require no network or interactive terminal.
"$b/lsof" -v >lsof.txt 2>&1
grep -iq 'lsof' lsof.txt
ok lsof
test -L "$b/netcat"
"$b/netcat" -h >nc.txt 2>&1 || test "$?" = 1
grep -iq 'usage:' nc.txt
ok netcat
"$b/drill" -v | grep -qi 'version'
ok drill
# Some iOS releases have UTF-8 but lack both named regional locales.
LC_ALL=C "$b/tmux" -V | grep -q '^tmux '
LC_ALL=UTF-8 "$b/tmux" -V | grep -q '^tmux '
ok tmux
"$b/htop" --version | grep -qi 'htop'
ok htop

printf 'rootless test data\n' >fixture.txt
"$b/file" -m "$prefix/share/file/magic.mgc" -b fixture.txt | grep -q 'text'
ok file
"$b/fd" --color=never '^fixture[.]txt$' . | grep -q 'fixture.txt$'
ok fd
"$b/rg" -q 'rootless test data' fixture.txt
ok ripgrep
