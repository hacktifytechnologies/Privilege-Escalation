    # T1053.005 – Scheduled Task Binary Abuse | Challenge Setup
    # Windows Server 2012 / 2016 / 2019 / 2025
    #Requires -RunAsAdministrator
    $ErrorActionPreference = 'Stop'

    $PlayerUsr  = "player"
    $PlayerPwd  = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
    $FlagPath   = "C:\Windows\System32\flag_T1053_005.txt"
    $Flag       = "HACKTIFY{SCHEDULED_TASK_BINARY_REPLACE_$(hostname)}"
    $TaskBinDir = "C:\ProgramData\ChallengeTask"
    $TaskBin    = "$TaskBinDir\maintenance.bat"

    Write-Host "[*] T1053.005 Scheduled Task Abuse Challenge Setup..."

    # Create player user
    if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
        New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    }

    # Create task binary directory – VULNERABLE: player has write access
    New-Item -ItemType Directory -Path $TaskBinDir -Force | Out-Null
    icacls $TaskBinDir /grant "${PlayerUsr}:(OI)(CI)(M)" | Out-Null

    # Create the legitimate task script
    @'
    @echo off
    echo Maintenance running at %date% %time% >> C:\Windows\Temp	ask.log
    '@  | Set-Content $TaskBin

    # Create scheduled task running as SYSTEM every 5 minutes
    $action   = New-ScheduledTaskAction -Execute "cmd.exe" -Argument "/c `"$TaskBin`""
    $trigger  = New-ScheduledTaskTrigger -RepetitionInterval (New-TimeSpan -Minutes 5) -Once -At (Get-Date)
    $settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew
    $princpl  = New-ScheduledTaskPrincipal -UserId "SYSTEM" -RunLevel Highest
    Register-ScheduledTask -TaskName "ChallengeMaintenance" -Action $action `
        -Trigger $trigger -Settings $settings -Principal $princpl -Force | Out-Null
    Write-Host "[+] Scheduled task 'ChallengeMaintenance' created (SYSTEM, every 5 min)"

    # Flag
    Set-Content -Path $FlagPath -Value $Flag
    $acl = Get-Acl $FlagPath
    $acl.SetAccessRuleProtection($true,$false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")
    $acl.AddAccessRule($rule)
    Set-Acl -Path $FlagPath -AclObject $acl

    @"
=== T1053.005 Scheduled Task Abuse Challenge ===
Login    : $PlayerUsr / Player@123!
Task     : ChallengeMaintenance (runs as SYSTEM every 5 min)
Script   : $TaskBin (check permissions!)
Goal     : Modify the task script to copy the flag, wait for task to run.
Flag     : $FlagPath → C:\Users\Public\flag.txt (after task runs)
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"

    Write-Host "[+] T1053.005 setup complete."
