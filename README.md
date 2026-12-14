# ios-rootless-tools

Command-line tools that rootless-jailbroken iOS (Dopamine / Procursus, `/var/jb`) is missing, or only ships in old
versions — built fresh for iOS 15+ (arm64 + arm64e) and packaged as rootless `.deb`s (`iphoneos-arm64`).

| Tool | Status | Why |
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
| `tmux`, `htop`, `file`, `fd`, `ripgrep`, `drill` | planned | missing or years out of date in Procursus |

## Build on macOS

Use Xcode with the iPhoneOS and macOS SDKs, Python 3.9+, ldid and dpkg-deb.
Run `make list`, `make jq` for one package or `make all` (also `make debs`).
Find packages in `out/` and source caches and slice logs from configure in
`build/`. Remove build/ to reset cached dependencies. See the
[recipe guide](tools/README-recipes.md) for adding tools.

Each core binary targets iOS 15.0. The build checks architectures, deployment
targets, dylib paths, signatures and a best-effort list of newer SDK imports.
Run `bash tests/host.sh` for native Darwin smoke tests. Device behavior still
needs validation, including process visibility with lsof and KERN_PROCARGS2.
The iPhone X can only test arm64. The arm64e slice is untested on hardware.
Use `make IOS_ARCHS=arm64 all` for thin binaries.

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
