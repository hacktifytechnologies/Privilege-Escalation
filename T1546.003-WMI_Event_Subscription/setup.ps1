# T1546.003 – WMI Event Subscription | Challenge Setup
# Windows Server 2012 / 2016 / 2019 / 2025
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$PlayerUsr = "player"; $PlayerPwd = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
$FlagPath  = "C:\Windows\System32\flag_T1546_003.txt"
$Flag      = "HACKTIFY{WMI_EVENT_SUBSCRIPTION_$(hostname)}"

Write-Host "[*] T1546.003 WMI Event Subscription Challenge Setup..."
if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    Add-LocalGroupMember -Group "Administrators" -Member $PlayerUsr
}

Set-Content -Path $FlagPath -Value $Flag
$acl = Get-Acl $FlagPath; $acl.SetAccessRuleProtection($true,$false)
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")))
Set-Acl -Path $FlagPath -AclObject $acl

@"
=== T1546.003 WMI Event Subscription Challenge ===
Login  : $PlayerUsr / Player@123!
Goal   : Create a WMI permanent event subscription that executes as SYSTEM
         and copies $FlagPath to C:\Users\Public\flag.txt
Objects: __EventFilter + CommandLineEventConsumer + __FilterToConsumerBinding
Hint   : WMI subscriptions in root\subscription namespace run as SYSTEM.
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"
Write-Host "[+] T1546.003 setup complete. Flag: $FlagPath"
