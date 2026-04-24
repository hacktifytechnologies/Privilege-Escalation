    # T1484.001 – Group Policy Modification | Challenge Setup
    # Windows Server 2012 / 2016 / 2019 / 2025 (standalone / AD member)
    # Simulates a misconfigured GPO startup script location writable by player.
    #Requires -RunAsAdministrator
    $ErrorActionPreference = 'Stop'

    $PlayerUsr   = "player"
    $PlayerPwd   = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
    $FlagPath    = "C:\Windows\System32\flag_T1484_001.txt"
    $Flag        = "HACKTIFY{GPO_STARTUP_SCRIPT_ABUSE_$(hostname)}"
    # Local GPO startup scripts directory
    $GPOScripts  = "C:\Windows\System32\GroupPolicy\Machine\Scripts\Startup"
    $ScriptIni   = "C:\Windows\System32\GroupPolicy\Machine\Scripts\scripts.ini"

    Write-Host "[*] T1484.001 Group Policy Modification Challenge Setup..."

    # Create player user
    if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
        New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    }

    # Create GPO scripts directory
    New-Item -ItemType Directory -Path $GPOScripts -Force | Out-Null

    # Create benign startup script (already configured in local GPO)
    $legitimateScript = "$GPOScripts\system_init.bat"
    @'
    @echo off
    echo System initialized at %date% %time% >> C:\Windows\Temp\gpo_startup.log
    '@ | Set-Content $legitimateScript

    # Create scripts.ini pointing to the startup script
    @'
    [Startup]
    0CmdLine=system_init.bat
    0Parameters=
    '@ | Set-Content $ScriptIni

    # VULNERABILITY: GPO Startup scripts directory is writable by player
    icacls $GPOScripts /grant "${PlayerUsr}:(OI)(CI)(M)" | Out-Null
    icacls $ScriptIni  /grant "${PlayerUsr}:(M)"         | Out-Null
    Write-Host "[+] $PlayerUsr has Modify access on $GPOScripts and scripts.ini"

    # Flag
    Set-Content -Path $FlagPath -Value $Flag
    $acl = Get-Acl $FlagPath
    $acl.SetAccessRuleProtection($true,$false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")
    $acl.AddAccessRule($rule)
    Set-Acl -Path $FlagPath -AclObject $acl

    # Apply local GPO so startup scripts are processed
    gpupdate /force 2>&1 | Out-Null

    @"
=== T1484.001 Group Policy Modification Challenge ===
Login    : $PlayerUsr / Player@123!
GPO Dir  : $GPOScripts  (check your permissions!)
scripts.ini: $ScriptIni
Goal     : Add a malicious startup script to the GPO scripts directory,
           update scripts.ini, force a gpupdate, and capture:
           $FlagPath → C:\Users\Public\flag.txt
Hint     : Startup scripts in Local GPO run as SYSTEM during machine startup
           OR when 'gpupdate /force' triggers synchronous policy application.
           Modify scripts.ini to include your script.
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"

    Write-Host "[+] T1484.001 setup complete."
