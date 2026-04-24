# Master Dependency Installer – ALL Windows Privilege Escalation Challenges
# Run ONCE on base Windows Server 2012/2016/2019/2025 before snapshot.
# Installs git (required for Caldera agent to clone the challenge repo).
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'

Write-Host "[*] Installing master dependencies for all Windows PE challenges..."

# Install git (used by Caldera caldera.yml commands to clone repo)
$gitInstaller = "$env:TEMP\git-installer.exe"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "[*] Downloading Git for Windows..."
    Invoke-WebRequest -Uri "https://github.com/git-for-windows/git/releases/download/v2.44.0.windows.1/Git-2.44.0-64-bit.exe" `
                      -OutFile $gitInstaller -UseBasicParsing
    Start-Process $gitInstaller -ArgumentList "/VERYSILENT /NORESTART" -Wait
    $env:PATH += ";C:\Program Files\Git\cmd"
    [Environment]::SetEnvironmentVariable("PATH","$env:PATH;C:\Program Files\Git\cmd","Machine")
    Write-Host "[+] Git installed"
} else {
    Write-Host "[+] Git already installed: $(git --version)"
}

# Ensure WMI service is running (T1546.003)
Start-Service winmgmt -ErrorAction SilentlyContinue

# Ensure Print Spooler is running (T1134.001)
Start-Service Spooler -ErrorAction SilentlyContinue

# Ensure Remote Registry is running (T1574.011)
Start-Service RemoteRegistry -ErrorAction SilentlyContinue

# Enable RDP (T1546.008)
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0 -ErrorAction SilentlyContinue

Write-Host "[+] All Windows dependencies ready. Take snapshot now."
Write-Host "[!] NOTE: Compile vuln_app.exe, payload.exe, injector.exe, payload.dll,"
Write-Host "    target_service.exe using MinGW-w64 and commit to GitHub repo before use."
