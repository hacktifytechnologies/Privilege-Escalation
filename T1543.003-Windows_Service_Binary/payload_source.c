/*
 * T1543.003 Challenge Payload – compile as payload.exe
 * When run as SYSTEM (via service), copies the flag to a world-readable location.
 * Compile (MinGW): x86_64-w64-mingw32-gcc payload_source.c -o payload.exe
 */
#include <windows.h>
int main(void) {
    CopyFileA("C:\\Windows\\System32\\flag_T1543_003.txt",
              "C:\\Users\\Public\\captured_flag.txt", FALSE);
    return 0;
}
