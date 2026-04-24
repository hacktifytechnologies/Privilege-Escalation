# T1134.001 – Token Impersonation via PrintSpoofer | Challenge Setup
# Windows Server 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$SvcUser  = "svc_webapp"
$SvcPass  = ConvertTo-SecureString "Svc@Webapp2024!" -AsPlainText -Force
$FlagPath = "C:\Windows\System32\flag_T1134_001.txt"
$Flag     = "HACKTIFY{TOKEN_IMPERSONATION_PRINTSPOOFER_$(hostname)}"
$ChalDir  = "C:\Challenge\T1134"

Write-Host "[*] T1134.001 Token Impersonation Challenge Setup..."

if (-not (Get-LocalUser -Name $SvcUser -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $SvcUser -Password $SvcPass -FullName "Web App Service" -PasswordNeverExpires
}

# Grant SeImpersonatePrivilege
$tempInf = "$env:TEMP\privs_t1134.inf"
$tempSdb = "$env:TEMP\privs_t1134.sdb"
@"
[Unicode]
Unicode=yes
[Version]
signature="`$CHICAGO`$"
Revision=1
[Privilege Rights]
SeImpersonatePrivilege = *S-1-5-20,*S-1-5-19,$SvcUser
"@ | Set-Content $tempInf -Encoding Unicode
secedit /configure /db $tempSdb /cfg $tempInf /quiet
Remove-Item $tempInf,$tempSdb -ErrorAction SilentlyContinue

New-Item -ItemType Directory -Path $ChalDir -Force | Out-Null
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Spoofer   = Join-Path $ScriptDir "PrintSpoofer64.exe"
if (Test-Path $Spoofer) {
    Copy-Item $Spoofer "$ChalDir\PrintSpoofer64.exe"
    Write-Host "[+] PrintSpoofer64.exe deployed to $ChalDir"
} else {
    Write-Warning "PrintSpoofer64.exe not found in $ScriptDir – commit it to GitHub folder."
}

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath
$acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

$Desktop = "C:\Users\$SvcUser\Desktop"
New-Item -ItemType Directory -Path $Desktop -Force | Out-Null
@"
=== T1134.001 Token Impersonation Challenge ===
You are: $SvcUser (has SeImpersonatePrivilege)
Tool   : C:\Challenge\T1134\PrintSpoofer64.exe
Goal   : Escalate to SYSTEM and read $FlagPath
Hint   : Named pipes + Spooler service = SYSTEM token
"@ | Set-Content "$Desktop\README.txt"
Write-Host "[+] T1134.001 setup complete."
