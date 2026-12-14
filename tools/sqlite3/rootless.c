// Shell commands and pipe redirections for the single-threaded SQLite CLI.
#include <errno.h>
#include <fcntl.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
static const char shell[] = "/var/jb/bin/sh";
static struct child {
    pid_t pid;
    FILE *stream;
    struct child *next;
} *children;

static int launch(pid_t *pid, const char *cmd, posix_spawn_file_actions_t *actions) {
    char *args[] = {"sh", "-c", (char *)cmd, NULL};
    return posix_spawn(pid, shell, actions, NULL, args, environ);
}

static int finish(pid_t pid) {
    int status;
    while (waitpid(pid, &status, 0) < 0)
        if (errno != EINTR) return -1;
    return status;
}

int jb_system(const char *cmd) {
    if (!cmd) return access(shell, X_OK) == 0;
    pid_t pid;
    int err = launch(&pid, cmd, NULL);
    if (err) { errno = err; return -1; }
    return finish(pid);
}

FILE *jb_popen(const char *cmd, const char *mode) {
    int fd[2], read_mode = *mode == 'r';
    struct child *c = malloc(sizeof *c);
    if (!c) return NULL;
    if (pipe(fd)) { free(c); return NULL; }
    int parent = fd[!read_mode], child = fd[read_mode];
    int err = 0;
    posix_spawn_file_actions_t actions;
    if (fcntl(parent, F_SETFD, FD_CLOEXEC) < 0 ||
        fcntl(child, F_SETFD, FD_CLOEXEC) < 0 ||
        !(c->stream = fdopen(parent, mode))) {
        err = errno;
        close(parent);
    } else {
        err = posix_spawn_file_actions_init(&actions);
        if (!err) {
            err = posix_spawn_file_actions_adddup2(&actions, child, read_mode ? 1 : 0);
            if (!err) err = launch(&c->pid, cmd, &actions);
            posix_spawn_file_actions_destroy(&actions);
        }
        if (err) fclose(c->stream);
    }
    close(child);
    if (err) { free(c); errno = err; return NULL; }
    c->next = children;
    children = c;
    return c->stream;
}

int jb_pclose(FILE *stream) {
    for (struct child **p = &children; *p; p = &(*p)->next) {
        struct child *c = *p;
        if (c->stream != stream) continue;
        *p = c->next;
        fclose(stream);
        pid_t pid = c->pid;
        free(c);
        return finish(pid);
    }
    errno = EINVAL;
    return -1;
}
