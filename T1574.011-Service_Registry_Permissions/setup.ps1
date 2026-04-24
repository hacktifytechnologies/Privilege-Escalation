# T1574.011 – Service Registry Permissions Weakness | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"
$PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$SvcName   = "ChallengeRegistrySvc"
$FlagPath  = "C:\Windows\System32\flag_T1574_011.txt"
$Flag      = "HACKTIFY{REGISTRY_SERVICE_PERMISSIONS_$($env:COMPUTERNAME)}"
$SvcRegKey = "HKLM:\SYSTEM\CurrentControlSet\Services\$SvcName"

Write-Host "[*] T1574.011 Service Registry Permissions Challenge Setup..."

if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
}

# Create a benign service
if (-not (Get-Service -Name $SvcName -ErrorAction SilentlyContinue)) {
    New-Service -Name $SvcName -BinaryPathName "C:\Windows\System32\svchost.exe -k netsvcs" `
                -DisplayName "Challenge Registry Service" -StartupType Manual | Out-Null
}

# Set vulnerable ACL on the service registry key – player gets SetValue
$regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey(
    "SYSTEM\CurrentControlSet\Services\$SvcName", $true)
$acl = $regKey.GetAccessControl()
$rule = New-Object System.Security.AccessControl.RegistryAccessRule(
    $PlayerUsr, "SetValue", "ContainerInherit,ObjectInherit", "None", "Allow")
$acl.AddAccessRule($rule)
$regKey.SetAccessControl($acl)
$regKey.Close()
Write-Host "[+] $PlayerUsr has SetValue on $SvcRegKey"

Set-Content -Path $FlagPath -Value $Flag
$acl2 = Get-Acl $FlagPath; $acl2.SetAccessRuleProtection($true,$false)
$acl2.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl2

$payload = "C:\Challenge\T1574\payload.exe"
New-Item -ItemType Directory -Path (Split-Path $payload) -Force | Out-Null
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (Test-Path (Join-Path $ScriptDir "payload.exe")) {
    Copy-Item (Join-Path $ScriptDir "payload.exe") $payload -Force
    Write-Host "[+] payload.exe deployed to $(Split-Path $payload)"
} else {
    Write-Warning "payload.exe not found – compile the C source and commit to GitHub folder."
}
icacls (Split-Path $payload) /grant "${PlayerUsr}:(OI)(CI)(F)" | Out-Null

$readme = @"
=== T1574.011 Service Registry Permissions Challenge ===
Login   : $PlayerUsr / Player@123!
Service : $SvcName
RegKey  : $SvcRegKey
Payload : $payload
Flag    : $FlagPath
Goal    : Modify the ImagePath registry value of $SvcName to point to your payload,
          restart the service, and capture the flag.
Hint    : Check your registry permissions with Get-Acl on the service registry key.
"@
Set-Content "C:\Users\Public\Desktop\README.txt" $readme
Write-Host "[+] T1574.011 setup complete."
