#pragma once
#include <sys/types.h>

// Linux Foundation uses a descriptor inherited by descendants to detect exit.
// Launch without that descriptor so waitpid observes the direct child only.
pid_t route_launch(const char *path, const char *directory, char *const env[],
                   int input, int output, int diagnostics);
int route_wait(pid_t pid, int blocking);
