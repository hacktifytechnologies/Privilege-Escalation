    # T1055.001 – DLL Injection | Challenge Setup
    # Windows Server 2016 / 2019 / 2025
    #Requires -RunAsAdministrator
    $ErrorActionPreference = 'Stop'

    $PlayerUsr  = "player"
    $PlayerPwd  = ConvertTo-SecureString "Player@123!" -AsPlainText -Force
    $FlagPath   = "C:\Windows\System32\flag_T1055_001.txt"
    $Flag       = "HACKTIFY{DLL_INJECTION_SYSTEM_PROCESS_$(hostname)}"
    $ChalDir    = "C:\Challenge\T1055"
    $SvcName    = "TargetService"

    Write-Host "[*] T1055.001 DLL Injection Challenge Setup..."

    # Create player user
    if (-not (Get-LocalUser -Name $PlayerUsr -ErrorAction SilentlyContinue)) {
        New-LocalUser -Name $PlayerUsr -Password $PlayerPwd -FullName "Challenge Player" -PasswordNeverExpires
    }

    # Challenge directory – world-readable/writable (player places payload.dll here)
    New-Item -ItemType Directory -Path $ChalDir -Force | Out-Null
    icacls $ChalDir /grant "Everyone:(OI)(CI)(F)" | Out-Null

    # Copy pre-compiled binaries from GitHub repo
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    foreach ($bin in @("injector.exe","payload.dll","target_service.exe")) {
        $src = Join-Path $ScriptDir $bin
        if (Test-Path $src) {
            Copy-Item $src "$ChalDir\$bin" -Force
            Write-Host "[+] $bin deployed to $ChalDir"
        } else {
            Write-Warning "$bin not found in $ScriptDir – compile from source and add to GitHub folder."
        }
    }

    # Install and start target service (runs as SYSTEM, stays resident for injection)
    if (Get-Service -Name $SvcName -ErrorAction SilentlyContinue) {
        Stop-Service -Name $SvcName -Force -ErrorAction SilentlyContinue
        sc.exe delete $SvcName | Out-Null; Start-Sleep 2
    }
    if (Test-Path "$ChalDir\target_service.exe") {
        sc.exe create $SvcName binPath= "`"$ChalDir\target_service.exe`"" obj= LocalSystem start= auto | Out-Null
        Start-Service -Name $SvcName -ErrorAction SilentlyContinue
        Write-Host "[+] TargetService running as SYSTEM (PID: $((Get-Process | Where-Object {$_.Name -eq 'target_service'}).Id))"
    }

    # Grant player SeDebugPrivilege (needed for cross-session injection)
    $tempInf = "$env:TEMP\sedebug.inf"
    $tempSdb = "$env:TEMP\sedebug.sdb"
    @"
[Unicode]
Unicode=yes
[Version]
signature="`$CHICAGO`$"
Revision=1
[Privilege Rights]
SeDebugPrivilege = *S-1-5-32-544,$PlayerUsr
"@ | Set-Content $tempInf -Encoding Unicode
    secedit /configure /db $tempSdb /cfg $tempInf /quiet
    Remove-Item $tempInf,$tempSdb -ErrorAction SilentlyContinue
    Write-Host "[+] SeDebugPrivilege granted to $PlayerUsr"

    # Flag
    Set-Content -Path $FlagPath -Value $Flag
    $acl = Get-Acl $FlagPath
    $acl.SetAccessRuleProtection($true,$false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")
    $acl.AddAccessRule($rule)
    Set-Acl -Path $FlagPath -AclObject $acl

    @"
=== T1055.001 DLL Injection Challenge ===
Login      : $PlayerUsr / Player@123!
Target Svc : TargetService (runs as SYSTEM – find its PID with tasklist)
Injector   : $ChalDir\injector.exe
Payload    : $ChalDir\payload.dll
Goal       : Inject payload.dll into the TargetService process,
             which copies $FlagPath to C:\Users\Public\flag.txt
Usage      : injector.exe <PID> <full_path_to_payload.dll>
Hint       : SeDebugPrivilege is required to open a SYSTEM process handle.
"@ | Set-Content "C:\Users\Public\Desktop\README.txt"

    Write-Host "[+] T1055.001 setup complete."
