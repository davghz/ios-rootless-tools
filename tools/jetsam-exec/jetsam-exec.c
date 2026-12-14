// jetsam-exec — run a program with a raised jetsam memory limit (jailbroken iOS).
// launchd gives third-party LaunchDaemons a 6 MB per-process cap. Start this as root from the daemon plist:
//   jetsam-exec <limit-MB> <user> <program> [args...]
// It sets the memory limit of ITS OWN pid, drops permanently to <user>, and exec()s the program — same pid, so the
// raised limit stays. It never touches other processes.   jetsam-exec --get <pid>   prints a pid's limits.
#include <errno.h>
#include <grp.h>
#include <pwd.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define MEMORYSTATUS_CMD_SET_MEMLIMIT_PROPERTIES 7
#define MEMORYSTATUS_CMD_GET_MEMLIMIT_PROPERTIES 8
#define MEMORYSTATUS_MEMLIMIT_ATTR_FATAL 0x1
typedef struct { int32_t memlimit_active; uint32_t memlimit_active_attr;
                 int32_t memlimit_inactive; uint32_t memlimit_inactive_attr; } memlimit_props_t;
extern int memorystatus_control(uint32_t command, int32_t pid, uint32_t flags, void *buffer, size_t size);

int main(int argc, char **argv) {
    if (argc == 3 && !strcmp(argv[1], "--get")) {
        memlimit_props_t p = {0};
        if (memorystatus_control(MEMORYSTATUS_CMD_GET_MEMLIMIT_PROPERTIES, atoi(argv[2]), 0, &p, sizeof p)) {
            perror("get"); return 1; }
        printf("active %d MB (fatal=%u)  inactive %d MB (fatal=%u)\n", p.memlimit_active,
               p.memlimit_active_attr & 1, p.memlimit_inactive, p.memlimit_inactive_attr & 1);
        return 0;
    }
    if (argc < 4) { fprintf(stderr, "usage: jetsam-exec <limit-MB> <user> <program> [args...] | --get <pid>\n"); return 2; }
    int mb = atoi(argv[1]);
    if (mb < 16 || mb > 2048) { fprintf(stderr, "limit must be 16..2048 MB\n"); return 2; }
    memlimit_props_t p = { mb, MEMORYSTATUS_MEMLIMIT_ATTR_FATAL, mb, MEMORYSTATUS_MEMLIMIT_ATTR_FATAL };
    if (memorystatus_control(MEMORYSTATUS_CMD_SET_MEMLIMIT_PROPERTIES, getpid(), 0, &p, sizeof p))
        fprintf(stderr, "jetsam-exec: could not raise limit: %s (continuing with the default)\n", strerror(errno));
    struct passwd *pw = getpwnam(argv[2]);
    if (!pw) { fprintf(stderr, "jetsam-exec: unknown user %s\n", argv[2]); return 1; }
    if (getuid() == 0 && (initgroups(pw->pw_name, pw->pw_gid) || setgid(pw->pw_gid) || setuid(pw->pw_uid))) {
        perror("jetsam-exec: drop privileges"); return 1; }
    if (pw->pw_uid != 0 && (setuid(0) == 0)) { fprintf(stderr, "jetsam-exec: privileges not dropped\n"); return 1; }
    execv(argv[3], &argv[3]);
    perror("jetsam-exec: exec"); return 127;
}
