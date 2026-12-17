#!/usr/bin/env bash
# Installs and starts the Wazuh agent on Ubuntu/Debian. Run as root.
# Usage: install-agent.sh <MANAGER_INTERNAL_IP> [AGENT_NAME]
set -euo pipefail
MANAGER="${1:?Usage: $0 <MANAGER_INTERNAL_IP> [AGENT_NAME]}"
NAME="${2:-$(hostname)}"

curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | gpg --no-default-keyring \
  --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list

apt-get update
WAZUH_MANAGER="$MANAGER" WAZUH_AGENT_NAME="$NAME" apt-get install -y wazuh-agent

systemctl daemon-reload
systemctl enable --now wazuh-agent
sleep 10
grep -i "connected" /var/ossec/logs/ossec.log | tail -3 || echo "Not connected yet - check /var/ossec/logs/ossec.log"
