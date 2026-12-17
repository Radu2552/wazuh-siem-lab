# 4. Windows agent

On `wazuh-windows` (Windows Server 2022), connected over RDP. This step caused most of the problems in the lab; they are all listed in [troubleshooting](06-troubleshooting.md).

## Option A: PowerShell (silent install)

Open **PowerShell as Administrator**. The script [`scripts/windows-agent/install-agent.ps1`](../scripts/windows-agent/install-agent.ps1) does all of this.

```powershell
# Download (note the /windows/ folder in the URL)
Invoke-WebRequest -Uri https://packages.wazuh.com/4.x/windows/wazuh-agent-4.14.11-1.msi `
  -OutFile $env:TEMP\wazuh-agent.msi

# Install and WAIT for msiexec to finish (no quotes around the values)
Start-Process msiexec.exe -Wait -ArgumentList `
  "/i $env:TEMP\wazuh-agent.msi /q WAZUH_MANAGER=10.156.0.3 WAZUH_AGENT_NAME=windows-agent /l*v C:\wazuh-install.log"

# Start the service
NET START WazuhSvc
```

Pitfalls I hit:

- `msiexec` returns immediately. Running `NET START WazuhSvc` right after it fails with *"The service name is invalid"*.
- The property is `WAZUH_AGENT_NAME`, not `WAZUH_MANAGER_NAME`.
- Quotes around the IP inside the `-ArgumentList` string break the command.

## Option B: graphical installer (what finally worked for me)

Copy-paste did not work in my RDP session, so typing long commands was error-prone. The GUI route needs almost no typing:

```powershell
cd $env:TEMP
.\wazuh-agent.msi
```

1. Accept the license → **Install** → check **Run Agent configuration interface** → **Finish**.
2. In **Wazuh Agent Manager**, set **Manager IP** to `10.156.0.3`.
3. **Clear** the *Authentication key* field (leave it empty, not `<insert_auth_key_here>`). Enrollment happens automatically.
4. **Save**, then **Manage → Start**.

![Windows agent GUI](../screenshots/03-windows-agent-gui.png)

With the GUI install the agent takes the hostname as its name (`wazuh-windows`).

## Verify

```powershell
Select-String -Path "C:\Program Files (x86)\ossec-agent\ossec.log" -Pattern "Connected" |
  Select-Object -Last 3
```

Both agents active in the dashboard:

![Both agents active](../screenshots/01-agents-overview.png)

Next: [Simulate attacks and analyze →](05-analysis.md)
