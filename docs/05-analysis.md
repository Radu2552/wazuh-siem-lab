# 5. Attack simulation and analysis

To check that detection works, I generated a few typical suspicious actions on each agent and looked at what Wazuh reported.

| Agent | Simulated action | Script |
|---|---|---|
| Linux | Repeated SSH logins with a non-existent user (brute-force) | [`generate-events.sh`](../scripts/linux-agent/generate-events.sh) |
| Linux | Change to `/etc/hosts` (file integrity) | same |
| Linux | New local user `testlinux` | same |
| Windows | New local user `testuser` | [`generate-events.ps1`](../scripts/windows-agent/generate-events.ps1) |
| Windows | `testuser` added to **Administrators** (privilege escalation) | same |
| Windows | Failed logon with an unknown user (`runas`) | same |

---

## Linux agent (`linux-agent`, ID 001)

### Threat Hunting

292 events in 24 hours. The relevant alerts:

| Rule | Level | Description |
|---|---|---|
| 5710 | 5 | sshd: Attempt to login using a non-existent user (one per SSH attempt) |
| 5901 | 8 | New group added to the system |
| 5902 | 8 | New user added to the system |
| 19003 | 5 | SCA summary: CIS score less than 80% |

![Linux threat hunting](../screenshots/08-linux-threat-hunting.png)

### Configuration Assessment (CIS Ubuntu Linux 24.04 LTS Benchmark v1.0.0)

**Score: 52%**. 125 checks passed, 112 failed and 42 were not applicable. A default Ubuntu cloud image is clearly not hardened.

![Linux SCA](../screenshots/09-linux-sca-cis-52.png)

### MITRE ATT&CK

Tactics: **Credential Access**, **Lateral Movement**, **Persistence**. Techniques: *Password Guessing*, *SSH*, *Create Account*. These match the simulated actions exactly.

![Linux MITRE](../screenshots/10-linux-mitre-attack.png)

---

## Windows agent (`wazuh-windows`, ID 002)

### Overview

Inventory (2 cores, 4 GB RAM, Intel Xeon 2.20 GHz), MITRE tactics and PCI DSS compliance mapping:

![Windows overview](../screenshots/11-windows-agent-overview.png)

### Threat Hunting

374 events in 24 hours. The relevant alerts:

| Rule | Level | Description |
|---|---|---|
| **60154** | **12** | **Administrators Group Changed** |
| 60109 | 8 | User account enabled or created |
| 60110 | 8 | User account changed |
| 60170 | 5 | Users Group Changed |
| 60160 | 5 | Domain Users Group Changed |
| 60122 | 5 | Logon Failure – Unknown user or bad password |
| 19005 | 9 | SCA summary: CIS score less than 30% |

![Windows threat hunting](../screenshots/12-windows-threat-hunting.png)

The level 12 alert in **Discover** (filter `rule.level: 12 to 14`) includes the Windows Event Log details: the added member's SID, the `Builtin` domain and the target group SID `S-1-5-32-544` (Administrators):

![Level 12 alert](../screenshots/14-windows-discover-level12-admin-group.png)

### Configuration Assessment (CIS Microsoft Windows Server 2022 Benchmark v2.0.0)

**Score: 26%**. 95 checks passed and 264 failed. Failed checks include *Enforce password history* and *Maximum password age*.

![Windows SCA](../screenshots/13-windows-sca-cis-26.png)

### MITRE ATT&CK

Tactics: **Defense Evasion** (5), **Persistence** (3), **Privilege Escalation** (3), **Impact** (1). Techniques: *Account Manipulation*, *Domain Policy Modification*, *Disable or Modify Tools*, *Account Access Removal*.

![Windows MITRE](../screenshots/15-windows-mitre-attack.png)

---

## Takeaways

- Every simulated action was detected and automatically mapped to MITRE ATT&CK and to compliance frameworks (PCI DSS, GDPR, HIPAA).
- Adding a user to Administrators is a level 12 alert, the most important signal in this lab.
- The SCA results give a concrete hardening plan: stricter password policies, SSH key-only authentication, full Windows auditing and the failed CIS controls.
