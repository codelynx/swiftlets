// A real route that can hold a slot, fill a pipe, or leave a pipe open.
#include <assert.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int main(void) {
    const char *path = getenv("REQUEST_PATH");
    assert(path);
    if (!strcmp(path, "/hold")) {
        char name[64];
        snprintf(name, sizeof name, "ready-%d", getpid());
        fclose(fopen(name, "w"));
        while (access("release", F_OK)) usleep(10000);
    } else if (!strcmp(path, "/hang")) {
        signal(SIGTERM, SIG_IGN);
        assert(getpgrp() == getpid());
        pid_t child = fork();
        assert(child >= 0);
        if (child == 0) {
            FILE *file = fopen("heartbeat", "w");
            for (int i = 0; i < 500; i++) {
                fputc('.', file);
                fflush(file);
                usleep(20000);
            }
            return 0;
        }
        sleep(10);
    } else if (!strcmp(path, "/detached") || !strcmp(path, "/background")) {
        pid_t child = fork();
        assert(child >= 0);
        if (child == 0) {
            assert(setsid() != -1);
            if (!strcmp(path, "/background")) {
                usleep(100000);
                fputs("background diagnostic\n", stderr);
            }
            sleep(5);
            return 0;
        }
        if (!strcmp(path, "/detached")) sleep(10);
    } else if (!strcmp(path, "/exact") || !strcmp(path, "/over")) {
        for (int i = 0; i < 4096; i++) printf("%01024d", 0);
        if (!strcmp(path, "/over")) putchar('x');
        return 0;
    } else if (!strcmp(path, "/noisy")) {
        fputs("old-diagnostic", stderr);
        for (int i = 0; i < 1024; i++) fprintf(stderr, "%01024d", 0);
        fputs("latest-diagnostic", stderr);
    }
    printf("ok");
    return 0;
}
