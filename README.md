# ios-rootless-tools

Command-line tools that rootless-jailbroken iOS (Dopamine / Procursus, `/var/jb`) is missing, or only ships in old
versions — built fresh for iOS 15+ (arm64 + arm64e) and packaged as rootless `.deb`s (`iphoneos-arm64`).

| Tool | Status | Why |
| --- | --- | --- |
| `jetsam-exec` | ✅ | launchd caps third-party LaunchDaemons at a few MB of RAM; this starts a daemon with a raised jetsam limit, then drops to the daemon's user |
| `pgrep` / `pkill` / `pidof` | planned | not shipped on iOS |
| `hostname`, `watch` | planned | not shipped on iOS |
| `sqlite3`, `jq`, `netcat`, `lsof`, `tmux`, `htop`, `file`, `fd`, `ripgrep`, `drill` | planned | missing or years out of date in Procursus |

## jetsam-exec

```sh
# in a LaunchDaemon plist (run as root; do not set UserName):
jetsam-exec <limit-MB> <user> <program> [args...]
jetsam-exec --get <pid>          # show a process's current limits
```

It raises the memory limit of its **own** pid (`memorystatus_control`), drops permanently to `<user>`, and `exec`s the
program — same pid, so the limit stays. It never changes other processes.

## Licenses

Original tools in this repo (e.g. `jetsam-exec`) are MIT. Ported upstream tools keep their own licenses; each tool's
directory records its upstream, version and license.
