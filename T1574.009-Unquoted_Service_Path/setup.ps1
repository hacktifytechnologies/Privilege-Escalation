# T1574.009 - Unquoted Service Path | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr  = "player"
$PlayerPwd  = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$SvcName    = "ChallengeUpdaterSvc"
$FlagPath   = "C:\Windows\System32\flag_T1574_009.txt"
$Flag       = "HACKTIFY{UNQUOTED_SERVICE_PATH_$($env:COMPUTERNAME)}"
$SvcBinFull = "C:\Program Files\Challenge App\Updater Service\Updater.exe"
$SvcBinDir  = "C:\Program Files\Challenge App\Updater Service"
$InterceptDir = "C:\Program Files\Challenge App"

Write-Host "[*] T1574.009 Unquoted Service Path Challenge Setup..."
if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
}
New-Item -ItemType Directory -Path $SvcBinDir -Force | Out-Null
Copy-Item "C:\Windows\System32\timeout.exe" $SvcBinFull -Force
icacls $InterceptDir /grant "${PlayerUsr}:(M)" | Out-Null
Write-Host "[+] $PlayerUsr has Modify on '$InterceptDir'"

if (Get-Service -Name $SvcName -ErrorAction SilentlyContinue) {
    Stop-Service -Name $SvcName -Force -ErrorAction SilentlyContinue
    sc.exe delete $SvcName | Out-Null; Start-Sleep 2
}
sc.exe create $SvcName `
    binPath= "C:\Program Files\Challenge App\Updater Service\Updater.exe" `
    start= demand obj= LocalSystem | Out-Null
Write-Host "[+] Service created WITHOUT quotes (vulnerable unquoted path)"

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

$readme = @"
=== T1574.009 Unquoted Service Path Challenge ===
Login   : $PlayerUsr / Player@123!
Service : $SvcName
Hint    : Run 'sc qc $SvcName' - notice no quotes around the path.
          Windows tries multiple path interpretations. You have write access somewhere.
Goal    : Place payload.exe at the right intercept path, restart service, capture $FlagPath
"@
Set-Content "C:\Users\Public\Desktop\README.txt" $readme
Write-Host "[+] T1574.009 setup complete."
