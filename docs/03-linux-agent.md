# 3. Linux agent

On `wazuh-linux` (Ubuntu 24.04), as root. The script [`scripts/linux-agent/install-agent.sh`](../scripts/linux-agent/install-agent.sh) does all of this.

## Add the Wazuh repository

```bash
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-default-keyring \
  --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
chmod 644 /usr/share/keyrings/wazuh.gpg

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  | tee /etc/apt/sources.list.d/wazuh.list
```

## Install and start the agent

The manager address is the server's **internal** IP:

```bash
apt-get update
WAZUH_MANAGER="10.156.0.3" WAZUH_AGENT_NAME="linux-agent" apt-get install -y wazuh-agent

systemctl daemon-reload
systemctl enable --now wazuh-agent
```

You can install the package while the server is still installing. Start the agent only once the server is ready.

> The agent version must not be newer than the manager. Both were 4.14.11 here.

## Verify

```bash
grep -i "connected" /var/ossec/logs/ossec.log | tail -3
# ... Connected to the server ([10.156.0.3]:1514/tcp).
```

The agent enrolls automatically on port 1515 and shows up as **active** in the dashboard:

![Linux agent active](../screenshots/02-linux-agent-active.png)

Next: [Install the Windows agent →](04-windows-agent.md)
