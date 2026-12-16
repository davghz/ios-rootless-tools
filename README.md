# ios-rootless-tools

Build 16 command-line packages for rootless iOS 15 and later. Each
`iphoneos-arm64` package targets the Dopamine / Procursus prefix `/var/jb`
and includes arm64 and arm64e binaries by default.

| Tool | Version | Purpose |
| --- | --- | --- |
| `jetsam-exec` | 1.0 | Run a daemon with a raised jetsam limit |
| `pgrep` | 1.0 | Match process names or arguments with extended regular expressions |
| `pkill` | 1.0 | Signal selected processes |
| `pidof` | 1.0 | Print PIDs for literal executable names |
| `hostname` | 1.0 | Read or set the host name |
| `watch` | 1.0 | Repeat a shell command and highlight changes |
| `sqlite3` | 3.55.0 | Includes linenoise and sqldiff |
| `jq` | 1.8.2 | JSON queries with bundled Oniguruma |
| `netcat` | LibreSSL 4.4.1 | OpenBSD nc with static TLS and a netcat alias |
| `lsof` | 4.99.7 | Darwin dialect without RPC portmapper lookup |
| `tmux` | 3.5a | Terminal multiplexer with static libevent and ncurses |
| `htop` | 3.4.1 | Process viewer with static ncurses |
| `file` | 5.46 | File type identification with a private magic database |
| `fd` | 10.5.2 | Fast `find` alternative written in Rust |
| `ripgrep` | 16.0.0 | Recursive search written in Rust |
| `drill` | 1.9.2 | `dig`/`nslookup` replacement from ldns, static OpenSSL |

For `awk` and `nawk`, see [One True Awk for iOS](https://github.com/davghz/awk-ios).
That project maintains the `original-awk` package, its tests and its releases.

## Build on macOS

Use Xcode with the iPhoneOS and macOS SDKs, Python 3.9+, ldid and dpkg-deb.
Run `make list`, `make jq` for one package or `make all` (also `make debs`).
Find packages in `out/` and source caches and slice logs from configure in
`build/`. Remove build/ to reset cached dependencies. See the
[recipe guide](tools/README-recipes.md) for adding tools.

Each core binary targets iOS 15.0. The build checks architectures, deployment
targets, dylib paths, signatures and a best-effort list of newer SDK imports.
Use `make IOS_ARCHS=arm64 all` for thin binaries.

The four C tools are built for both slices from static dependencies in `deps/`
(ncurses, libevent, OpenSSL; see the recipe guide). The Rust tools build their
arm64e slice with a nightly toolchain and `rust-src` (`-Z build-std`, since
arm64e-apple-ios is a tier-3 target); without those they fail with a hint to
use `make IOS_ARCHS=arm64 fd ripgrep`. ripgrep 16 needs Rust 1.96 or newer, so
its recipe uses the 1.99.1 toolchain instead of the shared 1.95.0 pin.

## Test the packages

Run `bash tests/host.sh` on macOS for the native Darwin checks. To test all
16 packages on a rootless device, put one build of each package in an empty
`out/` directory beside `tests/`. Run the following in the device shell.
It extracts the packages into a temporary directory and leaves the installed
versions in place.

```sh
(
    set -eu
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    for deb in out/com.davghz.tools.*.deb; do
        dpkg-deb -x "$deb" "$stage"
    done
    /var/jb/bin/sh tests/ios.sh "$stage/var/jb/usr"
)
```

The smoke tests cover process selection, text and database operations,
CLI startup, the netcat alias and the packaged magic database. They use
local data and make no network requests. The arm64 suite passed on an
iPhone X running iOS 15.6.1. The arm64e builds still need hardware testing.

## Usage notes

- pgrep and pkill support `-f -x -i -l -a -n -o -u -P -c`. Use
  `pgrep -a -u mobile pattern` to show arguments or `pkill -TERM -x name`
  to request termination. pkill is silent unless counting or reporting errors.
  Short process names can be truncated by Darwin. Full arguments can require
  root and fall back to the short name. pidof accepts multiple literal names.
- watch runs its command through /var/jb/bin/sh. Use `-n seconds` (0.1 to
  86400), `-d` for terminal highlighting, `-t` to omit the heading and `-e`
  to return the first failing status. Each refresh displays up to 1 MiB.
- The upstream packages replace their namesakes in Procursus. OpenBSD nc
  has different options from GNU netcat. In particular, GNU `-e` command
  execution is unavailable. SQLite shell commands use /var/jb/bin/sh.
- tmux and htop link ncurses statically but read the compiled terminal
  database from `/var/jb/usr/share/terminfo` (the Procursus `ncurses-term`
  package, a dependency). tmux uses `/var/jb/bin/sh` for panes,
  `default-shell` and pipe-pane. Starting with package revision `3.5a-2`,
  tmux also tries the iOS `UTF-8` locale when `en_US.UTF-8` and `C.UTF-8`
  are unavailable. Global configuration lives in
  `/var/jb/etc/tmux.conf` and `/var/jb/etc/htoprc`. htop's disk-I/O and
  battery meters are unavailable on iOS (the SDK has no IOKit storage/power
  headers).
- `file` uses its own database at `/var/jb/usr/share/file/magic.mgc`, so it
  can be installed alongside Procursus `libmagic1` without a file conflict.
- drill links OpenSSL statically for DNSSEC and uses `/var/jb/etc/ssl` as the
  OpenSSL directory. Its trust anchor is `/var/jb/etc/unbound/root.key`
  (pass `-k` to use another file); it has no package dependencies.
- fd and ripgrep have no dependencies. `fd` replaces Procursus's `fd` (8.6.0)
  and `fd-find` elsewhere; `rg` replaces Procursus's `ripgrep` (12.1.1).

## jetsam-exec

```sh
# in a LaunchDaemon plist (run as root; do not set UserName):
/var/jb/usr/libexec/jetsam-exec <limit-MB> <user> <program> [args...]
/var/jb/usr/libexec/jetsam-exec --get <pid>          # show a process's current limits
```

It raises the memory limit of its **own** pid (`memorystatus_control`), drops permanently to `<user>`, and `exec`s the
program — same pid, so the limit stays. It never changes other processes.

## Licenses

Original tools in this repo (e.g. `jetsam-exec`) are MIT. Ported upstream tools keep their own licenses; each tool's
directory records its upstream, version and license.
