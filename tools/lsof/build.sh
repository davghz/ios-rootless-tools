compat=$BUILD/compat
for h in libproc.h sys/proc_info.h sys/user.h net/route.h netinet/tcp_fsm.h sys/kern_control.h; do
    mkdir -p "$compat/$(dirname "$h")"
    cp "$MACOS_SDK/usr/include/$h" "$compat/$h"
done
export CPPFLAGS="$CPPFLAGS -DHASNORPC_H -idirafter $compat"
sed -i "" "/include <rpc\//d" lib/dialects/darwin/dlsof.h
./configure $CONFIGURE_ARGS
sed -E -i '' 's/^(#define LSOF_(CC|HOST|LOGNAME|USER|CCFLAGS|LDFLAGS|SYSINFO)) .*/\1 ""/' autotools/version.h
make -j"$JOBS" lsof
install -m755 lsof "$DESTDIR$PREFIX/bin/"
