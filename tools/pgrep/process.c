// Darwin process selection shared by pgrep, pkill and pidof.
#include <sys/types.h>
#include <sys/sysctl.h>
#include <err.h>
#include <errno.h>
#include <limits.h>
#include <pwd.h>
#include <regex.h>
#include <signal.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static const char *prog;

static void usage(void) {
    fprintf(stderr, "usage: %s %s[-fxilac] [-n | -o] [-u user,...] [-P ppid,...] pattern\n"
                    "       pidof name ...\n", prog, !strcmp(prog,"pkill") ? "[-signal] " : "");
    exit(2);
}

static int signal_number(const char *name) {
    if (!strncasecmp(name, "SIG", 3)) name += 3;
    for (int i = 1; i < NSIG; i++)
        if (sys_signame[i] && !strcasecmp(name, sys_signame[i])) return i;
    char *end;
    long n = strtol(name, &end, 10);
    return end != name && !*end && n >= 0 && n < NSIG ? (int)n : -1;
}

struct ids { unsigned long *values; size_t count; };

static void parse_ids(struct ids *ids, char *arg, bool users) {
    char *item;
    while ((item = strsep(&arg, ","))) {
        if (!*item) usage();
        struct passwd *pw = users ? getpwnam(item) : NULL;
        char *end;
        errno = 0;
        unsigned long id = pw ? pw->pw_uid : strtoul(item, &end, 10);
        if (!pw && (*end || errno || id > (users ? UINT_MAX : INT_MAX))) usage();
        ids->values = realloc(ids->values, (ids->count + 1) * sizeof(id));
        if (!ids->values) err(3, "realloc");
        ids->values[ids->count++] = id;
    }
}

static bool includes(struct ids ids, unsigned long id) {
    for (size_t i = 0; i < ids.count; i++) if (ids.values[i] == id) return true;
    return !ids.count;
}

static struct kinfo_proc *snapshot(size_t *count) {
    int mib[] = {CTL_KERN, KERN_PROC, KERN_PROC_ALL, 0};
    for (int i = 0; i < 5; i++) {
        size_t bytes;
        if (sysctl(mib, 4, NULL, &bytes, NULL, 0)) err(3, "process list size");
        bytes += 32 * sizeof(struct kinfo_proc);
        struct kinfo_proc *p = malloc(bytes);
        if (!p) err(3, "malloc");
        if (!sysctl(mib, 4, p, &bytes, NULL, 0)) {
            *count = bytes / sizeof(*p);
            return p;
        }
        free(p);
        if (errno != ENOMEM) break;
    }
    err(3, "process list");
}

// KERN_PROCARGS2 is argc, path, padding, then argv and environment.
// Stop strictly at argc even when more strings follow.
static char *command(pid_t pid, bool full) {
    static char *buffer;
    static size_t capacity;
    if (!buffer) {
        int max, mib[] = {CTL_KERN, KERN_ARGMAX};
        size_t len = sizeof max;
        if (sysctl(mib, 2, &max, &len, NULL, 0) || max <= 0) return NULL;
        capacity = max;
        buffer = malloc(capacity);
        if (!buffer) err(3, "malloc");
    }
    int mib[] = {CTL_KERN, KERN_PROCARGS2, pid}, argc;
    size_t len = capacity;
    if (sysctl(mib, 3, buffer, &len, NULL, 0) || len <= sizeof argc) return NULL;
    memcpy(&argc, buffer, sizeof argc);
    char *path = buffer + sizeof argc, *end = buffer + len;
    char *p = memchr(path, 0, end - path);
    if (!p || argc < 1) return NULL;
    if (!full) {
        char *slash = strrchr(path, '/');
        return slash ? slash + 1 : path;
    }
    while (p < end && !*p) p++;
    char *start = p;
    for (int i = 0; i < argc; i++) {
        p = memchr(p, 0, end - p);
        if (!p) return NULL;
        if (i + 1 < argc) *p++ = ' ';
    }
    return start;
}

static bool named(const char *name, char **names) {
    for (; *names; names++) {
        const char *slash = strrchr(*names, '/');
        if (!strcmp(name, slash ? slash + 1 : *names)) return true;
    }
    return false;
}

int main(int argc, char **argv) {
    prog = getprogname();
    bool pkill = !strcmp(prog, "pkill"), pidof = !strcmp(prog, "pidof");
    bool full = false, exact = false, list = false, args = false, count = false;
    int order = 0, sig = SIGTERM, flags = REG_EXTENDED, opt;
    struct ids users = {0}, parents = {0};
    if (pkill && argc > 1 && argv[1][0] == '-') {
        int n = signal_number(argv[1]+1);
        if (n >= 0) { sig = n; argc--; argv++; }
    }
    while ((opt = getopt(argc, argv, pidof ? "" : "fxilanou:P:c")) != -1) {
        switch (opt) {
        case 'f': full = true; break;
        case 'x': exact = true; break;
        case 'i': flags |= REG_ICASE; break;
        case 'l': list = true; break;
        case 'a': args = true; break;
        case 'n': if (order < 0) usage(); order = 1; break;
        case 'o': if (order > 0) usage(); order = -1; break;
        case 'u': parse_ids(&users, optarg, true); break;
        case 'P': parse_ids(&parents, optarg, false); break;
        case 'c': count = true; break;
        default: usage();
        }
    }
    argv += optind;
    argc -= optind;
    if (pidof ? !argc : (argc > 1 || (!argc && !users.count && !parents.count))) usage();
    regex_t regex;
    if (!pidof && argc) {
        int rc = regcomp(&regex, *argv, flags);
        if (rc) {
            char msg[256];
            regerror(rc, &regex, msg, sizeof msg);
            errx(2, "%s", msg);
        }
    }

    size_t total, matches = 0;
    struct kinfo_proc *table = snapshot(&total);
    for (size_t i = 0; i < total; i++) {
        struct kinfo_proc *p = &table[i];
        pid_t pid = p->kp_proc.p_pid;
        if (pid <= 0 || pid == getpid() || !includes(users, p->kp_eproc.e_ucred.cr_uid)
            || !includes(parents, p->kp_eproc.e_ppid)) continue;
        char *name = p->kp_proc.p_comm;
        char *text = full || pidof ? command(pid, full) : NULL;
        if (!text) text = name;
        if (pidof) {
            if (!named(name, argv) && !named(text, argv)) continue;
        } else if (argc) {
            regmatch_t m;
            int rc = regexec(&regex, text, 1, &m, 0);
            if (rc == REG_NOMATCH) continue;
            if (rc) errx(3, "regular expression failed");
            if (exact && (m.rm_so || m.rm_eo != (regoff_t)strlen(text))) continue;
        }
        if (order && matches) {
            struct timeval a = p->kp_proc.p_starttime, b = table[0].kp_proc.p_starttime;
            if (order > 0 ? timercmp(&a, &b, >) : timercmp(&a, &b, <)) table[0] = *p;
        } else table[matches++] = *p;
    }
    size_t successes = 0;
    for (size_t i = 0; i < matches; i++) {
        pid_t pid = table[i].kp_proc.p_pid;
        if (pkill && kill(pid, sig)) { warn("%d", pid); continue; }
        successes++;
        if (count || pkill) continue;
        if (pidof) printf("%s%d", i ? " " : "", pid);
        else if (args || list) {
            char *line = args || full ? command(pid, true) : NULL;
            printf("%d %s\n", pid, line ? line : table[i].kp_proc.p_comm);
        } else printf("%d\n", pid);
    }
    if (pidof && matches) putchar('\n');
    if (count) printf("%zu\n", matches);
    return successes ? 0 : 1;
}
