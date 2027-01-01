#ifdef __linux__
#define _GNU_SOURCE
#include "RouteLauncher.h"
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <signal.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

// Amazon Linux 2 predates posix_spawn_file_actions_addchdir_np. Keep the
// post-fork path entirely in C, with no allocations or Swift runtime calls.
pid_t route_launch(const char *path, const char *directory, char *const env[],
                   int input, int output, int diagnostics) {
    char *const argv[] = { (char *)path, NULL };
    long limit = sysconf(_SC_OPEN_MAX);
    if (limit < 0 || input < 3 || output < 3 || diagnostics < 3) {
        errno = EINVAL;
        return -1;
    }
    pid_t pid = fork();
    if (pid < 0) return -1;
    if (pid == 0) {
        // Give the server's event loops CPU headroom, like nice -n 10.
        // Linux's raw getpriority syscall returns 20 minus the nice value.
        long raw = syscall(SYS_getpriority, PRIO_PROCESS, 0);
        if (raw < 1) _exit(126);
        long child_nice = (20 - raw) + 10;
        if (child_nice > 19) child_nice = 19;
        if (syscall(SYS_setpriority, PRIO_PROCESS, 0, child_nice) < 0) {
            _exit(126);
        }
        if (signal(SIGPIPE, SIG_DFL) == SIG_ERR || setpgid(0, 0) || chdir(directory) ||
            dup2(input, 0) < 0 || dup2(output, 1) < 0 || dup2(diagnostics, 2) < 0) {
            _exit(126);
        }
        // Older glibc headers may lack close_range even on recent kernels.
#if !defined(SYS_close_range) && (defined(__aarch64__) || defined(__x86_64__))
#define SYS_close_range 436
#endif
#ifdef SYS_close_range
        if (syscall(SYS_close_range, 3U, UINT_MAX, 0U) != 0)
#endif
        {
            for (long fd = 3; fd < limit; ++fd) close((int)fd);
        }
        execve(path, argv, env);
        _exit(127);
    }
    // Either the parent wins this race or the child has set its own group.
    setpgid(pid, pid);
    return pid;
}

// -1 means still running. A wait error is never reported as success.
int route_wait(pid_t pid, int blocking) {
    int status;
    pid_t result;
    do {
        result = waitpid(pid, &status, blocking ? 0 : WNOHANG);
    } while (result < 0 && errno == EINTR);
    if (result == 0) return -1;
    if (result < 0) return 127;
    if (WIFSIGNALED(status)) return 128 + WTERMSIG(status);
    return WEXITSTATUS(status);
}
#endif
