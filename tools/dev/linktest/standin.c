/* Stand-ins for the programs the launcher runs in a setup, chosen by this program's own name (tools/dev/linktest/links.py): the translator
   (python on Windows, translate elsewhere): four empty files in the last argument's folder; zig: writes the file after -o; innoextract:
   the folder LINKTEST_COPY into the one after -d, as app. No part of the game, nothing else needed. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <direct.h>
#define mkdir(p, m) _mkdir(p)
#else
#include <sys/stat.h>
#endif
static int put(const char *dir, const char *name, const char *from)
{
    char p[2048], q[2048], b[4096];
    size_t n = 0;
    snprintf(p, sizeof p, "%s/%s", dir, name);
    FILE *i = NULL, *o = fopen(p, "wb");
    if (!o) return 1;
    if (from) {
        snprintf(q, sizeof q, "%s/%s", from, name);
        if (!(i = fopen(q, "rb"))) return 1;
        n = fread(b, 1, sizeof b, i);
        fclose(i);
    }
    fwrite(b, 1, n, o);
    return fclose(o) != 0;
}
int main(int c, char **v)
{
    const char *a = NULL;
    if (strstr(v[0], "innoextract")) {
        char d[2048], e[2060];
        const char *from = getenv("LINKTEST_COPY");
        for (int i = 1; i + 1 < c; i++) if (!strcmp(v[i], "-d")) a = v[i + 1];
        if (!a || !from) return 1;
        snprintf(d, sizeof d, "%s/app", a);
        snprintf(e, sizeof e, "%s/data", d);
        mkdir(d, 0755), mkdir(e, 0755);
        return put(d, "Game.exe", from) || put(d, "data/a.dat", from);
    }
    if (strstr(v[0], "zig")) {
        for (int i = 1; i + 1 < c; i++) if (!strcmp(v[i], "-o")) a = v[i + 1];
        FILE *o = a ? fopen(a, "wb") : NULL;
        return !o || fputs("built", o) < 0 || fclose(o);
    }
    a = v[c - 1];
    return put(a, "funcs.h", NULL) || put(a, "code_000.c", NULL) || put(a, "table.c", NULL) || put(a, "stubs.c", NULL);
}
