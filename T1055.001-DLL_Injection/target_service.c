/*
 * T1055.001 Challenge – Target Service (runs as SYSTEM)
 * A simple service that stays resident for injection.
 * Compile (MinGW): x86_64-w64-mingw32-gcc target_service.c -o target_service.exe -lkernel32
 * Install: sc create TargetService binPath= "C:\Challenge\T1055\target_service.exe" obj= LocalSystem
 */
#include <windows.h>
#include <stdio.h>

SERVICE_STATUS        gSvcStatus;
SERVICE_STATUS_HANDLE gSvcStatusHandle;

void WINAPI SvcCtrlHandler(DWORD dwCtrl) {
    if (dwCtrl == SERVICE_CONTROL_STOP) {
        gSvcStatus.dwCurrentState = SERVICE_STOPPED;
        SetServiceStatus(gSvcStatusHandle, &gSvcStatus);
    }
}

void WINAPI SvcMain(DWORD dwArgc, LPTSTR *lpszArgv) {
    gSvcStatusHandle = RegisterServiceCtrlHandler("TargetService", SvcCtrlHandler);
    gSvcStatus.dwServiceType  = SERVICE_WIN32_OWN_PROCESS;
    gSvcStatus.dwCurrentState = SERVICE_RUNNING;
    gSvcStatus.dwControlsAccepted = SERVICE_ACCEPT_STOP;
    SetServiceStatus(gSvcStatusHandle, &gSvcStatus);
    /* Stay resident */
    while (gSvcStatus.dwCurrentState == SERVICE_RUNNING) Sleep(5000);
}

int main(void) {
    SERVICE_TABLE_ENTRY DispatchTable[] = {
        {"TargetService", (LPSERVICE_MAIN_FUNCTION)SvcMain}, {NULL, NULL}
    };
    StartServiceCtrlDispatcher(DispatchTable);
    return 0;
}
