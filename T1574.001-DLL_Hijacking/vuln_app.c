/*
 * T1574.001 – Vulnerable Application (compile as vuln_app.exe)
 * Calls LoadLibrary("missing_dll.dll") without a full path.
 * Compile (MinGW): x86_64-w64-mingw32-gcc vuln_app.c -o vuln_app.exe
 */
#include <windows.h>
#include <stdio.h>
int main(void) {
    printf("[*] ChallengeApp v1.0 starting...\n");
    HMODULE h = LoadLibraryA("missing_dll.dll");
    if (!h) printf("[-] Could not load missing_dll.dll (Error: %lu)\n", GetLastError());
    else    { printf("[+] missing_dll.dll loaded.\n"); FreeLibrary(h); }
    printf("[*] App completed.\n");
    return 0;
}
