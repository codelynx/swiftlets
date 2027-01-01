// Loopback tests that need several incomplete requests at the same time.
#include <arpa/inet.h>
#include <assert.h>
#include <signal.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

static struct sockaddr_in address;
static char payload[1024 * 1024];

static void send_all(int fd, const char *data, size_t size) {
    while (size) {
        ssize_t n = write(fd, data, size);
        assert(n > 0);
        data += n;
        size -= n;
    }
}

static int connection(void) {
    int fd = socket(AF_INET, SOCK_STREAM, 0);
    assert(fd >= 0 && connect(fd, (void *)&address, sizeof(address)) == 0);
    return fd;
}

static int upload(void) {
    int fd = connection();
    const char *head = "POST /health.txt HTTP/1.1\r\nHost: localhost\r\nContent-Length: 1048576\r\n\r\n";
    send_all(fd, head, strlen(head));
    return fd;
}

static void expect(int fd, int code) {
    char line[128] = {0};
    size_t i = 0;
    while (i + 1 < sizeof(line) && read(fd, line + i, 1) == 1 && line[i++] != '\n') {}
    int actual = 0;
    if (sscanf(line, "HTTP/1.1 %d", &actual) != 1 || actual != code) {
        fprintf(stderr, "Expected %d, got %s\n", code, line);
        exit(1);
    }
    close(fd);
}

int main(int argc, char **argv) {
    assert(argc == 2);
    alarm(30);
    address.sin_family = AF_INET;
    address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    address.sin_port = htons(atoi(argv[1]));
    int pipeline = connection();
    const char *requests = "GET /ok HTTP/1.1\r\nHost: localhost\r\n\r\n"
                           "GET /health.txt HTTP/1.1\r\nHost: localhost\r\n\r\n";
    send_all(pipeline, requests, strlen(requests));
    char replies[4096] = {0};
    size_t used = 0;
    while (!strstr(replies, "alive")) {
        ssize_t n = read(pipeline, replies + used, sizeof(replies) - 1 - used);
        assert(n > 0);
        used += n;
    }
    char *first = strstr(replies, "ok");
    assert(first && first < strstr(replies, "alive"));
    close(pipeline);
    puts("PASS: pipelined dynamic and static responses in order");
    int idle = upload();
    struct pollfd uploads[17];
    for (int i = 0; i < 17; i++) uploads[i] = (struct pollfd){upload(), POLLIN, 0};
    int probe = upload();
    send_all(probe, payload, sizeof(payload));
    expect(probe, 200); // Declared lengths consumed no capacity.
    // Event loops race to reserve bytes. Any one of the uploads can be rejected.
    for (int i = 0; i < 17; i++) send_all(uploads[i].fd, payload, sizeof(payload) - 1);
    assert(poll(uploads, 17, 5000) > 0);
    int rejected = 0;
    for (int i = 0; i < 17; i++) {
        if (uploads[i].revents & POLLIN) {
            expect(uploads[i].fd, 503);
            rejected++;
        } else {
            close(uploads[i].fd);
        }
    }
    assert(rejected > 0);
    expect(idle, 408);
    probe = upload();
    send_all(probe, payload, sizeof(payload));
    expect(probe, 200);
    puts("PASS: actual-byte accounting, aggregate rejection, upload timeout and recovery");
}
