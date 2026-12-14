#include <sys/param.h>
#include <err.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv) {
    char name[MAXHOSTNAMELEN + 1] = {0};
    int short_name = argc == 2 && !strcmp(argv[1], "-s");
    if (argc == 1 || short_name) {
        if (gethostname(name, sizeof name - 1)) err(1, "gethostname");
        if (short_name) name[strcspn(name, ".")] = 0;
        puts(name);
    } else if (argc == 2 && argv[1][0] != '-' && argv[1][0]) {
        if (sethostname(argv[1], strlen(argv[1]))) err(1, "sethostname");
    } else errx(2, "usage: hostname [-s | name]");
    return 0;
}
