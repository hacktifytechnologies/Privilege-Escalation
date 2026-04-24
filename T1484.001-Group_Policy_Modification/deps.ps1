# Dependency installer for T1484.001 – Group Policy Modification
# Requires: GroupPolicy PowerShell module (available on Server with RSAT / AD DS)
# For standalone (non-AD) machine, Local Group Policy is used.
# Install RSAT tools for AD environments:
# Install-WindowsFeature RSAT-AD-Tools -IncludeManagementTools
Write-Host "[*] For AD environment: Ensure RSAT-AD-Tools is installed."
Write-Host "[*] For standalone: Local Group Policy (gpedit.msc) used – no extra deps needed."
