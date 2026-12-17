# Installs and starts the Wazuh agent on Windows. Run in PowerShell as Administrator.
# Usage: .\install-agent.ps1 -Manager 10.156.0.3 -AgentName windows-agent
param(
    [Parameter(Mandatory = $true)][string]$Manager,
    [string]$AgentName = $env:COMPUTERNAME,
    [string]$Version = "4.14.11"
)
$ErrorActionPreference = "Stop"
$msi = "$env:TEMP\wazuh-agent.msi"

# Note the /windows/ folder: without it the download returns 403
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-$Version-1.msi" -OutFile $msi

# -Wait matters: msiexec returns immediately otherwise, and the service does not exist yet.
# No quotes around the values inside the argument string.
Start-Process msiexec.exe -Wait -ArgumentList "/i $msi /q WAZUH_MANAGER=$Manager WAZUH_AGENT_NAME=$AgentName /l*v C:\wazuh-install.log"

Start-Service WazuhSvc
Start-Sleep -Seconds 10
Select-String -Path "C:\Program Files (x86)\ossec-agent\ossec.log" -Pattern "Connected" | Select-Object -Last 3
