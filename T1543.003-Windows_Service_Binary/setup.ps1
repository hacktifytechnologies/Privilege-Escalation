# T1543.003 – Windows Service Binary Weak Permissions | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$SvcName   = "ChallengeUpdater"
$SvcBinDir = "C:\Program Files\ChallengeApp"
$SvcBin    = "$SvcBinDir\updater.exe"
$FlagPath  = "C:\Windows\System32\flag_T1543_003.txt"
$Flag      = "HACKTIFY{SERVICE_BINARY_REPLACEMENT_$(hostname)}"
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force

Write-Host "[*] T1543.003 Windows Service Binary Permissions Challenge Setup..."
if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
}
New-Item -ItemType Directory -Path $SvcBinDir -Force | Out-Null
Copy-Item "C:\Windows\System32\timeout.exe" $SvcBin -Force
icacls $SvcBin /grant "${PlayerUsr}:(M)" /T | Out-Null
Write-Host "[+] Weak ACL: $PlayerUsr has Modify on $SvcBin"

if (Get-Service -Name $SvcName -ErrorAction SilentlyContinue) {
    Stop-Service -Name $SvcName -Force -ErrorAction SilentlyContinue
    sc.exe delete $SvcName | Out-Null; Start-Sleep 2
}
New-Service -Name $SvcName -BinaryPathName "`"$SvcBin`" /T 30 /NOBREAK" `
            -DisplayName "Challenge Updater Service" -StartupType Manual | Out-Null
$svc = Get-WmiObject Win32_Service -Filter "Name='$SvcName'"
$svc.ChangeStartName("LocalSystem",$null) | Out-Null

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

@"
=== T1543.003 Service Binary Replacement Challenge ===
Login   : $PlayerUsr / Player@123!
Service : $SvcName (runs as SYSTEM)
Binary  : $SvcBin
Goal    : Replace the service binary, trigger service restart, read $FlagPath
Hint    : Check file permissions on the service executable with icacls.
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"
Write-Host "[+] T1543.003 setup complete."
