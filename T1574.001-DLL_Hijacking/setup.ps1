# T1574.001 – DLL Search Order Hijacking | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr   = "player"; $PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath    = "C:\Windows\System32\flag_T1574_001.txt"
$Flag        = "HACKTIFY{DLL_SEARCH_ORDER_HIJACK_$(hostname)}"
$AppDir      = "C:\ChallengeApp"; $WritableDir = "C:\ChallengeApp\plugins"

Write-Host "[*] T1574.001 DLL Search Order Hijacking Challenge Setup..."
if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
}
New-Item -ItemType Directory -Path $AppDir      -Force | Out-Null
New-Item -ItemType Directory -Path $WritableDir -Force | Out-Null

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (Test-Path (Join-Path $ScriptDir "vuln_app.exe")) {
    Copy-Item (Join-Path $ScriptDir "vuln_app.exe") "$AppDir\vuln_app.exe" -Force
    Write-Host "[+] vuln_app.exe deployed"
} else { Write-Warning "vuln_app.exe not found – compile from vuln_app.c and commit to GitHub." }

icacls $WritableDir /grant "${PlayerUsr}:(OI)(CI)(M)" /T | Out-Null
$currentPath = [Environment]::GetEnvironmentVariable("PATH","Machine")
if ($currentPath -notlike "*ChallengeApp\plugins*") {
    [Environment]::SetEnvironmentVariable("PATH","$WritableDir;$currentPath","Machine")
    Write-Host "[+] Added $WritableDir to system PATH"
}

$action   = New-ScheduledTaskAction  -Execute "$AppDir\vuln_app.exe"
$trigger  = New-ScheduledTaskTrigger -RepetitionInterval (New-TimeSpan -Minutes 5) -Once -At (Get-Date)
$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew
$princpl  = New-ScheduledTaskPrincipal -UserId "SYSTEM" -RunLevel Highest
Register-ScheduledTask -TaskName "ChallengeAppUpdater" -Action $action -Trigger $trigger `
                       -Settings $settings -Principal $princpl -Force | Out-Null
Write-Host "[+] Scheduled task 'ChallengeAppUpdater' created (SYSTEM, every 5 min)"

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

@"
=== T1574.001 DLL Search Order Hijacking Challenge ===
Login    : $PlayerUsr / Player@123!
App      : $AppDir\vuln_app.exe (runs as SYSTEM via scheduled task every 5 min)
Writable : $WritableDir (you have Modify access!)
Goal     : Plant malicious_dll.dll as missing_dll.dll in the DLL search path, then capture $FlagPath
Hint     : Use strings or Procmon to find which DLL the app tries to load and fails.
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"
Write-Host "[+] T1574.001 setup complete."
