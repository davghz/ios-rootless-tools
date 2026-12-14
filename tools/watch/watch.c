#include <sys/wait.h>
#include <err.h>
#include <errno.h>
#include <math.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#ifndef SHELL_PATH
#define SHELL_PATH "/var/jb/bin/sh"
#endif
#define LIMIT (1024 * 1024)
extern char **environ;

static void check(int code) {
    if (code) errx(1, "spawn: %s", strerror(code));
}

// Drain both output streams even after filling the display buffer.
static int run(char *command, char *out) {
    int fd[2], status;
    if (pipe(fd)) err(1, "pipe");
    posix_spawn_file_actions_t actions;
    check(posix_spawn_file_actions_init(&actions));
    check(posix_spawn_file_actions_addclose(&actions, fd[0]));
    check(posix_spawn_file_actions_adddup2(&actions, fd[1], STDOUT_FILENO));
    check(posix_spawn_file_actions_adddup2(&actions, fd[1], STDERR_FILENO));
    check(posix_spawn_file_actions_addclose(&actions, fd[1]));
    char *argv[] = {"sh", "-c", command, NULL};
    pid_t child;
    check(posix_spawn(&child, SHELL_PATH, &actions, NULL, argv, environ));
    posix_spawn_file_actions_destroy(&actions);
    close(fd[1]);
    char buf[8192];
    size_t used = 0;
    for (;;) {
        ssize_t n = read(fd[0], buf, sizeof buf);
        if (n < 0 && errno == EINTR) continue;
        if (n < 0) err(1, "read");
        if (!n) break;
        for (ssize_t i = 0; i < n && used < LIMIT; i++) {
            unsigned char c = buf[i];
            out[used++] = c < 32 && c != '\n' && c != '\t' ? '?' : c;
        }
    }
    out[used] = 0;
    close(fd[0]);
    while (waitpid(child, &status, 0) < 0)
        if (errno != EINTR) err(1, "waitpid");
    return WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
}

static void usage(void) {
    errx(2, "usage: watch [-dte] [-n seconds] command [args ...]");
}

int main(int argc, char **argv) {
    bool diff = false, title = true, stop = false, terminal = isatty(1);
    double interval = 2;
    int option;
    while ((option = getopt(argc, argv, "n:dte")) != -1) {
        char *end;
        switch (option) {
        case 'n':
            interval = strtod(optarg, &end);
            if (*end || !isfinite(interval) || interval < 0.1 || interval > 86400) usage();
            break;
        case 'd': diff = true; break;
        case 't': title = false; break;
        case 'e': stop = true; break;
        default: usage();
        }
    }
    if (optind == argc) usage();
    size_t length = 0;
    for (int i = optind; i < argc; i++) length += strlen(argv[i]) + 1;
    char *cmd = malloc(length), *now = malloc(LIMIT + 1), *last = malloc(LIMIT + 1);
    if (!cmd || !now || !last) err(1, "malloc");
    char *p = cmd;
    for (int i = optind; i < argc; i++) {
        p = stpcpy(p, argv[i]);
        if (i + 1 < argc) *p++ = ' ';
    }
    struct timespec delay = {(time_t)interval, (long)((interval - (time_t)interval) * 1e9)};
    bool first = true;
    size_t previous = 0;
    for (;;) {
        int status = run(cmd, now);
        if (terminal) printf("\033[H\033[2J");
        if (title) printf("Every %gs: %s\n\n", interval, cmd);
        bool highlighted = false;
        size_t size = strlen(now);
        for (size_t i = 0; i < size; i++) {
            // Change video mode only between UTF-8 characters.
            if ((now[i] & 0xc0) != 0x80) {
                size_t j = i + 1;
                while (j < size && (now[j] & 0xc0) == 0x80) j++;
                bool changed = terminal && diff && !first && now[i] != '\n' &&
                               (j > previous || memcmp(now+i, last+i, j-i));
                if (changed != highlighted) {
                    fputs(changed ? "\033[7m" : "\033[0m", stdout);
                    highlighted = changed;
                }
            }
            putchar(now[i]);
        }
        if (highlighted) printf("\033[0m");
        if (!size || now[size-1] != '\n') putchar('\n');
        if (fflush(stdout) || ferror(stdout)) return 1;
        if (stop && status) return status;
        previous = size;
        first = false;
        char *tmp = last;
        last = now;
        now = tmp;
        nanosleep(&delay, NULL);
    }
}
