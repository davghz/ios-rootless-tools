# fd 10.5.2, aarch64-apple-ios with the pinned stable toolchain.  The arm64e
# slice is built with nightly + rust-src (-Z build-std), since arm64e-apple-ios
# is a tier-3 target; use IOS_ARCHS=arm64 if that toolchain is unavailable.
# fd's default "use-jemalloc" feature is disabled: its arm64 iOS objects pull in
# a macOS-only ___chkstk_darwin.
# Panic locations in dependencies would otherwise embed $HOME (cargo registry,
# rustup toolchain) and stage.py rejects host paths in the binaries.
export RUSTFLAGS="--remap-path-prefix=$HOME=/.build"

case "$ARCH" in
arm64)
    # Use the toolchain's own bin directory: a Homebrew rustc earlier in PATH
    # would otherwise be picked up instead of the toolchain's.
    bindir=$(dirname "$(rustup which --toolchain 1.95.0 rustc)")
    PATH="$bindir:$PATH" cargo build --release --locked --target aarch64-apple-ios \
        --no-default-features
    bin=target/aarch64-apple-ios/release/fd
    ;;
arm64e)
    rustup component list --toolchain nightly-2026-12-13 --installed 2>/dev/null | grep -q '^rust-src' || {
        echo "error: arm64e needs 'rustup toolchain install nightly-2026-12-13 --component rust-src'" >&2
        echo "hint: build arm64 only with 'make IOS_ARCHS=arm64 fd'" >&2
        exit 1
    }
    bindir=$(dirname "$(rustup which --toolchain nightly-2026-12-13 rustc)")
    PATH="$bindir:$PATH" cargo build --release --locked --target arm64e-apple-ios \
        --no-default-features -Z build-std=std,panic_abort
    bin=target/arm64e-apple-ios/release/fd
    ;;
esac

install -m755 "$bin" "$DESTDIR$PREFIX/bin/fd"
