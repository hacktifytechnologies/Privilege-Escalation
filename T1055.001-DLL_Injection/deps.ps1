# Dependency installer for T1055.001 – DLL Injection
# Requires MinGW-w64 for compiling the injector and payload DLL.
# Run on base image before snapshot:
#   choco install mingw -y
# Or use pre-compiled injector.exe and payload.dll from the GitHub repo.
Write-Host "[*] Ensure MinGW-w64 is installed OR place pre-compiled binaries in GitHub folder."
Write-Host "[*] Pre-compiled files needed: injector.exe, payload.dll"
