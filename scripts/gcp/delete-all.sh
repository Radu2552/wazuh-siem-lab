#!/usr/bin/env bash
# PERMANENTLY deletes the lab VMs, their disks and the dashboard firewall rule.
set -euo pipefail
ZONE="${ZONE:-europe-west3-a}"
gcloud compute instances delete wazuh-server wazuh-linux wazuh-windows --zone="$ZONE"
gcloud compute firewall-rules delete allow-wazuh-dashboard
