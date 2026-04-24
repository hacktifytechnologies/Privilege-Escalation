# Dependency installer for T1134.001 – Token Impersonation
# Requires Print Spooler service (enabled by default on most Windows Server versions).
# Pre-compiled PrintSpoofer64.exe must be committed to the GitHub challenge folder.
# Source: https://github.com/itm4n/PrintSpoofer (build offline and commit binary)
Write-Host "[*] Ensure PrintSpoofer64.exe is committed to the T1134.001 GitHub folder."
Write-Host "[*] Enabling Print Spooler service (required for exploit):"
Start-Service Spooler -ErrorAction SilentlyContinue
Set-Service   Spooler -StartupType Automatic
