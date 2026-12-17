# Wazuh SIEM Lab on Google Cloud

A small security monitoring lab built for the **Cyber Security Incidents Management** course: one **Wazuh 4.14.11** server and two monitored endpoints, a **Linux** agent and a **Windows** agent, all running as virtual machines on Google Cloud Compute Engine.

The repository documents how the lab was built step by step, the problems I ran into along the way and how I solved them, and what Wazuh detected when I simulated a few common attacks.

![Both agents connected to the Wazuh manager](screenshots/01-agents-overview.png)

## Architecture

```mermaid
flowchart LR
    you([Browser]) -- "HTTPS 443<br/>(only my IP)" --> server
    subgraph gcp["Google Cloud – VPC default, europe-west3-a"]
        server["wazuh-server<br/>Ubuntu 24.04<br/>manager + indexer + dashboard<br/>10.156.0.3"]
        linux["wazuh-linux<br/>Ubuntu 24.04<br/>Wazuh agent 001<br/>10.156.0.4"]
        win["wazuh-windows<br/>Windows Server 2022<br/>Wazuh agent 002<br/>10.156.0.5"]
        linux -- "1514/1515 TCP" --> server
        win -- "1514/1515 TCP" --> server
    end
```

| VM | Role | Machine type | OS | Internal IP |
|---|---|---|---|---|
| `wazuh-server` | Wazuh manager, indexer, dashboard | e2-standard-2 (2 vCPU, 8 GB RAM, 50 GB) | Ubuntu 24.04 LTS | 10.156.0.3 |
| `wazuh-linux` | Linux agent (ID 001) | e2-small (2 vCPU, 2 GB RAM, 20 GB) | Ubuntu 24.04.5 LTS | 10.156.0.4 |
| `wazuh-windows` | Windows agent (ID 002) | e2-medium (2 vCPU, 4 GB RAM, 50 GB) | Windows Server 2022 Datacenter | 10.156.0.5 |

**Why Google Cloud?** My laptop is an Apple Silicon (ARM) MacBook, where running x86 Linux and Windows VMs locally was not an option. Cloud VMs gave me normal x86 machines on a shared private network.

## Documentation

| Step | Guide |
|---|---|
| 1 | [Create the VMs and firewall rule on Google Cloud](docs/01-gcp-setup.md) |
| 2 | [Install the Wazuh server (all-in-one)](docs/02-wazuh-server.md) |
| 3 | [Install the Linux agent](docs/03-linux-agent.md) |
| 4 | [Install the Windows agent](docs/04-windows-agent.md) |
| 5 | [Simulate attacks and analyze the results](docs/05-analysis.md) |
| 6 | [Troubleshooting – every problem I hit and the fix](docs/06-troubleshooting.md) |
| 7 | [Costs, stopping and cleaning up](docs/07-costs-and-cleanup.md) |

The full written report is in [`report/`](report/), in English and in Romanian.

## Quick start

```bash
# 1. Create the three VMs and the dashboard firewall rule
./scripts/gcp/create-vms.sh

# 2. On wazuh-server
sudo bash scripts/server/install-wazuh.sh

# 3. On wazuh-linux
sudo bash scripts/linux-agent/install-agent.sh 10.156.0.3 linux-agent
```

```powershell
# 4. On wazuh-windows (PowerShell as Administrator)
.\scripts\windows-agent\install-agent.ps1 -Manager 10.156.0.3 -AgentName windows-agent
```

## Results at a glance

| | Linux agent | Windows agent |
|---|---|---|
| Events in 24 h | 292 | 374 |
| Simulated attacks detected | Failed SSH logins with a non-existent user (rule 5710), new user and group (5901, 5902) | Failed logon (60122), new user (60109), user added to **Administrators** (60154, level 12) |
| CIS benchmark (SCA) | CIS Ubuntu 24.04 v1.0.0: **52%** (125 passed, 112 failed) | CIS Windows Server 2022 v2.0.0: **26%** (95 passed, 264 failed) |
| MITRE ATT&CK tactics | Credential Access, Lateral Movement, Persistence | Defense Evasion, Persistence, Privilege Escalation, Impact |

Details and screenshots are in [docs/05-analysis.md](docs/05-analysis.md).

## Lessons learned

- Use the **exact version** in Wazuh download URLs (`/4.14/`); the generic `/4.x/` installer path returns an XML error page.
- On Windows, `msiexec` returns immediately; wait for it (`Start-Process -Wait`) before starting `WazuhSvc`.
- Agents should talk to the manager over the **internal** IP; only the dashboard needs to be exposed, and only to your own IP.
- A fresh cloud image is far from hardened: the SCA scores (52% and 26%) are a useful to-do list for hardening.

## Repository layout

```
├── docs/            step-by-step guides
├── scripts/
│   ├── gcp/         create, start, stop and delete the VMs
│   ├── server/      Wazuh all-in-one install
│   ├── linux-agent/ agent install + attack simulation
│   └── windows-agent/ agent install + attack simulation
├── screenshots/     dashboard captures
└── report/          full report (PDF, EN + RO)
```
