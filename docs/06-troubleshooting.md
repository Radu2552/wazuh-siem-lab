# 6. Troubleshooting

Every problem I hit while building the lab, in the order it happened.

## 1. Local VMs on an Apple Silicon Mac

**Problem:** I could not run the lab locally.
**Cause:** On an ARM MacBook, VirtualBox does not run x86 Linux/Windows VMs properly, and Parallels was not an option.
**Fix:** Run all three VMs on Google Cloud Compute Engine (normal x86 machines).

## 2. Windows VMs are not included in the free trial

```
ERROR: (gcloud.compute.instances.create) Could not fetch resource:
 - Windows VM instances are not included with the free trial. To use them,
   first enable billing on your account.
```

**Cause:** Windows images carry a paid license, so they are blocked on free-trial accounts.
**Fix:** Activate the full account (Console → **Activate full account**). The remaining free credits are kept and still used.

## 3. The installer is an XML error page

```
./wazuh-install.sh: line 1: syntax error near unexpected token `newline'
./wazuh-install.sh: line 1: `<?xml version="1.0" encoding="UTF-8"?>'
```

**Cause:** `https://packages.wazuh.com/4.x/wazuh-install.sh` does not exist; the server returns an XML error page instead of the script.
**Fix:** Use the exact minor version: `https://packages.wazuh.com/4.14/wazuh-install.sh`.

## 4. Index pattern timeout on the first dashboard load

```
[Monitoring index pattern] Error creating index pattern id [wazuh-monitoring-*]: timeout of 20000ms exceeded
[Statistics index pattern] Error creating index pattern id [wazuh-statistics-*]: timeout of 20000ms exceeded
[Alerts index pattern] timeout of 20000ms exceeded
```

![Index pattern timeout](../screenshots/05-dashboard-index-pattern-timeout.png)

**Cause:** Right after installation the indexer was still initializing and answered slowly.
**Fix:** Wait 1–2 minutes and press the refresh buttons. If the timeouts persist, check the cluster health and restart the services in order:

```bash
curl -k -u admin:<PASSWORD> "https://localhost:9200/_cluster/health?pretty"
systemctl restart wazuh-indexer && sleep 30 && systemctl restart wazuh-manager filebeat wazuh-dashboard
```

## 5. 403 Forbidden when downloading the Windows MSI

**Cause:** Wrong URL; the `/windows/` folder was missing.
**Fix:** `https://packages.wazuh.com/4.x/windows/wazuh-agent-4.14.11-1.msi`

## 6. "The service name is invalid" after msiexec

![403 and invalid service](../screenshots/06-windows-msi-403-and-service-invalid.png)

**Cause:** `msiexec` runs asynchronously, so `NET START WazuhSvc` ran before the service existed. I had also typed `WAZUH_MANAGER_NAME` instead of `WAZUH_AGENT_NAME`.
**Fix:** Wait for the installer with `Start-Process msiexec.exe -Wait ...` (or pipe to `| Out-Null`) and use the correct property name.

## 7. PowerShell parameter errors

```
Start-Process : A parameter cannot be found that matches parameter name 'ArgumetList'.
Start-Process : A positional parameter cannot be found that accepts argument '10.156.0.3 ...'
```

![PowerShell errors](../screenshots/07-powershell-argumentlist-errors.png)

**Cause:** A typo (`ArgumetList`), then extra quotes around the IP *inside* the `-ArgumentList` string, which closed the string early.
**Fix:** `-ArgumentList "/i ... /q WAZUH_MANAGER=10.156.0.3 WAZUH_AGENT_NAME=windows-agent"` with no inner quotes.

## 8. No copy-paste in the RDP session

**Cause:** Clipboard redirection was disabled in the RDP client.
**Fix:** Use the graphical installer (almost no typing), or enable **Clipboard** under *Edit PC → Devices & Audio* in Windows App. A third option is a GCE startup script (`windows-startup-script-ps1` metadata) run from your own machine.

## 9. "Auth key not imported – Require import of authentication key"

**Cause:** The agent was not enrolled yet, and the field held the placeholder `<insert_auth_key_here>`.
**Fix:** Clear the field, set the Manager IP, **Save**, then **Manage → Start**. Auto-enrollment on port 1515 registers the agent.

## 10. The Windows agent is named `wazuh-windows`

**Cause:** The GUI install does not pass `WAZUH_AGENT_NAME`, so the hostname is used.
**Fix:** None needed, since the name still identifies the machine. To rename it, remove the agent on the manager and enroll it again with the desired name.
