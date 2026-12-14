#!/bin/bash
# Native Darwin smoke tests. Signal only our own sleep children.
set -euo pipefail
tmp=$(mktemp -d)
trap 'kill ${old:-} ${new:-} 2>/dev/null || true; rm -rf "$tmp"' EXIT
clang -Wall -Wextra -Werror tools/pgrep/process.c -o "$tmp/pgrep"
cp "$tmp/pgrep" "$tmp/pkill"
cp "$tmp/pgrep" "$tmp/pidof"
clang -Wall -Wextra -Werror -DSHELL_PATH='"/bin/sh"' tools/watch/watch.c -o "$tmp/watch"
clang -Wall -Wextra -Werror tools/hostname/hostname.c -o "$tmp/hostname"
test "$("$tmp/hostname")" = "$(hostname)"
sleep 52 & old=$!
sleep 0.1
sleep 53 & new=$!
sleep 0.1
test "$("$tmp/pgrep" -P $$ -u "$(id -u)" -cix 'slee(p|x)')" = 2
test "$("$tmp/pgrep" -P $$ -o sleep)" = "$old"
test "$("$tmp/pgrep" -P $$ -n sleep)" = "$new"
test "$("$tmp/pgrep" -P $$ -fl 'sleep 53$')" = "$new sleep 53"
test "$("$tmp/pgrep" -P $$ -a -o sleep)" = "$old sleep 52"
"$tmp/pidof" sleep | grep -qw "$old"
"$tmp/pgrep" -P $$ -x slee && exit 1
"$tmp/pgrep" '[' 2>/dev/null && exit 1 || test $? = 2
"$tmp/pkill" -0 -P $$ -x sleep
"$tmp/pkill" -TERM -P $$ -n -x sleep
wait "$new" 2>/dev/null && exit 1 || test $? = 143
unset new
kill -0 "$old"
"$tmp/watch" -ten 0.1 'echo done; exit 7' > "$tmp/output" && exit 1 || test $? = 7
test "$(cat "$tmp/output")" = done
echo 'Darwin smoke tests passed'
