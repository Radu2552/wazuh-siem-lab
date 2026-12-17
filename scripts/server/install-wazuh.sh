#!/usr/bin/env bash
# All-in-one Wazuh install (indexer + manager + filebeat + dashboard). Run as root on wazuh-server.
# Use the exact minor version: the generic /4.x/ installer URL returns an XML error page.
set -euo pipefail
WAZUH_VERSION="${WAZUH_VERSION:-4.14}"

apt-get update && apt-get install -y curl
curl -sO "https://packages.wazuh.com/${WAZUH_VERSION}/wazuh-install.sh"
bash ./wazuh-install.sh -a

echo
echo "Admin password (also in wazuh-install-files.tar):"
tar -O -xf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt | grep -A1 "'admin'"
