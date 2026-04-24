#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
/* INTENTIONALLY VULNERABLE – red-team training only */
int main(void) {
    printf("[Maintenance] Running diagnostics...\n");
    system("date");   /* 'date' resolved via PATH – exploitable */
    printf("[Maintenance] Complete.\n");
    return 0;
}
