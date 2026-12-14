# Recipe interface

Make discovers tools/NAME/recipe.sh. Use Bash assignments only in recipe.sh.
Example for an upstream tool (replace the URL and digest).

    PKG=example
    VERSION=1.0
    REVISION=1
    DESCRIPTION="Example utility"
    SECTION=Utilities
    HOMEPAGE=https://example.org
    UPSTREAM=$HOMEPAGE
    LICENSE=MIT
    LICENSE_FILES=(LICENSE)
    SOURCES=("https://example.org/source.tar.gz sha256")
    ARCHS="arm64 arm64e"
    DEPENDS="ncurses-term"
    CONFLICTS=example
    REPLACES=example
    PROVIDES="example (= $VERSION)"
    BUILD_DEPS=(ncurses)
    ENTITLEMENTS=""

REVISION, ARCHS and SECTION default as shown. Relationship fields, BUILD_DEPS
and ENTITLEMENTS are optional. ENTITLEMENTS is relative to the recipe.
Use ARCHS=arm64 for stable Rust; the arm64e slice needs the pinned
nightly (see below). Sources are extracted with one enclosing
directory removed into SRC, subsequent archives into SRC/source2 etc.
With SOURCES=() the recipe directory is copied to SRC. LICENSE_FILES are
relative to SRC. patches/*.patch apply in lexical order with -p1.

The driver executes build.sh with Bash in SRC per slice. Install under
"$DESTDIR$PREFIX/bin" etc. Environment includes ROOT, RECIPE (absolute directory),
ARCH, SRC, BUILD, DESTDIR, JOBS, JBROOT=/var/jb, PREFIX=/var/jb/usr, SDKROOT,
MACOS_SDK, IPHONEOS_DEPLOYMENT_TARGET=15.0, DEPS_PREFIX, CC, CXX (both include
target and sysroot), CFLAGS, CPPFLAGS, CXXFLAGS, LDFLAGS, AR, RANLIB,
CONFIG_SITE, CONFIGURE_ARGS (cross host/build, --prefix=$PREFIX, static only),
CARGO="rustup run 1.95.0 cargo", CARGO_TARGET=aarch64-apple-ios.
Optional post_stage.sh runs once with merged DESTDIR before signing.
Use identical nonbinary files and symlink targets across architectures.

deps/NAME uses the same layout. PREFIX is then DEPS_PREFIX and DESTDIR is empty.
Install static libraries directly there. Shared deps are cached per architecture.
Use /var/jb/bin/sh on device. Point ncurses at /var/jb/usr/share/terminfo
owned by ncurses-term. Give file a private magic database to avoid libmagic1.

## TUI tools and static dependencies

The TUI/search tools use three dependency recipes, built on demand for each
architecture into `build/deps/<arch>/prefix`:

- `deps/ncurses` — wide-character static `libncursesw`/`libtinfow`, configured
  with `--with-default-terminfo-dir=/var/jb/usr/share/terminfo`. The terminal
  database itself is not packaged here: tmux and htop depend on the Procursus
  `ncurses-term` package, which owns that directory (it already contains
  `tmux-256color`, `screen-256color` and `xterm-256color`). The iOS port needs
  a one-line `lib_baudrate.c` fix because the SDK lacks `<sys/ttydev.h>`.
- `deps/libevent` — static `libevent_core`/`libevent_extra` for tmux.
- `deps/openssl` — static `libcrypto`/`libssl` for drill. It is configured
  with a `/var/jb` prefix so no host paths are compiled into the libraries
  (stage.py rejects them) and installed through a temporary `DESTDIR` into the
  deps prefix.

Note that the driver's `CONFIGURE_ARGS` include `--enable-static`, which tmux
and htop interpret as "link the program statically". Those two recipes filter
the flag out; their dependencies are static archives already. The driver also
passes `--build` with the kernel version, which some older `config.sub`
scripts reject, so recipes pass `--build=x86_64-apple-darwin` to force proper
cross-compilation detection.

Native helper builds (the host `file` used to compile `magic.mgc`) must unset
`SDKROOT` and `IPHONEOS_DEPLOYMENT_TARGET`: with either set, clang targets
iPhoneOS and produces a binary that cannot run on the Mac.

## Rust tools

fd and ripgrep build with the pinned toolchains' `cargo` for
`aarch64-apple-ios`. Their arm64e slice
uses the pinned `nightly-2026-12-13` plus `rust-src` and
`-Z build-std=std,panic_abort`, because `arm64e-apple-ios` is a tier-3 target;
without that toolchain the recipes stop with instructions to build arm64 only. Both invoke cargo through the
toolchain's own `bin` directory so a Homebrew `rustc` in `PATH` is not picked
up, and both set `--remap-path-prefix` for `$HOME` because panic locations in
crates would otherwise embed the registry path and fail the host-path audit.
ripgrep 16 requires Rust 1.96+, so its recipe uses 1.99.1 rather than the
shared 1.95.0 pin.

## iOS patches and compat headers

Each patched tool keeps its diff under `patches/` (applied with `-p1`) and the
headers the iOS SDK omits under `compat/`: tmux needs `<libproc.h>` (plus
`proc_fdinfo` for its closefrom), and htop needs `<libproc.h>` and
`<net/route.h>`. htop's patch compiles out its IOKit disk-I/O and battery
readers with `-DHT_IOS`; the iOS SDK has no IOKit storage/power headers.
tmux's patch supplies `system(3)` for `lock-command` and points its shell
fallback at `/var/jb/bin/sh`, since a rootless jailbreak has no `/bin/sh`.
