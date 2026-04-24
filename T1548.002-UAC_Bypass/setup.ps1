# T1548.002 – UAC Bypass via fodhelper.exe | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUser = "player"
$PlayerPass = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath   = "C:\Windows\System32\flag_T1548_002.txt"
$Flag       = "HACKTIFY{UAC_FODHELPER_BYPASS_$(hostname)}"

Write-Host "[*] T1548.002 UAC Bypass Challenge Setup..."

if (-not (Get-LocalUser -Name $PlayerUser -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUser -Password $PlayerPass -FullName "Challenge Player" -PasswordNeverExpires
}
Add-LocalGroupMember -Group "Administrators" -Member $PlayerUser -ErrorAction SilentlyContinue

# Set UAC to Default (prompt for admin elevation)
$uacKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
Set-ItemProperty -Path $uacKey -Name "ConsentPromptBehaviorAdmin" -Value 5
Set-ItemProperty -Path $uacKey -Name "EnableLUA"                  -Value 1
Set-ItemProperty -Path $uacKey -Name "PromptOnSecureDesktop"      -Value 1

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath
$acl.SetAccessRuleProtection($true, $false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

$Desktop = "C:\Users\$PlayerUser\Desktop"
New-Item -ItemType Directory -Path $Desktop -Force | Out-Null
@"
=== T1548.002 UAC Bypass Challenge ===
Login : $PlayerUser / Player@123!
Goal  : Bypass UAC to read C:\Windows\System32\flag_T1548_002.txt
Hint  : Look for auto-elevating Microsoft binaries that trust HKCU registry paths.
"@ | Set-Content "$Desktop\README.txt"
Write-Host "[+] T1548.002 setup complete. Flag: $FlagPath"
