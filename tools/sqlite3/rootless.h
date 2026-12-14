#include <stdio.h>
#include <stdlib.h>
int jb_system(const char *);
FILE *jb_popen(const char *, const char *);
int jb_pclose(FILE *);
#define system jb_system
#define popen jb_popen
#define pclose jb_pclose
