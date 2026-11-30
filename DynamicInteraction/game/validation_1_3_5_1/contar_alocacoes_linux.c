/* Sonda de ensaio para Linux/glibc. Crie um arquivo de contagem por processo.
   O jogo lê o contador apenas nos dois limites da janela de medição. */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <unistd.h>

extern void *__libc_malloc(size_t);
extern void *__libc_calloc(size_t, size_t);
extern void *__libc_realloc(void *, size_t);

static _Atomic uint64_t *calls;

__attribute__((constructor)) static void open_counter(void) {
    const char *path = getenv("ROSE_ALLOC_FILE");
    if (!path || !*path) return;
    int fd = open(path, O_RDWR | O_CREAT | O_EXCL, 0600);
    if (fd < 0) return;
    if (ftruncate(fd, sizeof(*calls)) == 0) {
        void *p = mmap(NULL, sizeof(*calls), PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
        if (p != MAP_FAILED) calls = p;
    }
    close(fd);
}

static inline void count_call(void) {
    if (calls) atomic_fetch_add_explicit(calls, 1, memory_order_relaxed);
}
void *malloc(size_t n) { count_call(); return __libc_malloc(n); }
void *calloc(size_t n, size_t s) { count_call(); return __libc_calloc(n, s); }
void *realloc(void *p, size_t n) { count_call(); return __libc_realloc(p, n); }
