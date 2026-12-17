#!/usr/bin/env bash
# Stops the VMs. Disks are kept (and still billed); CPU, RAM and the Windows license are not.
set -euo pipefail
ZONE="${ZONE:-europe-west3-a}"
gcloud compute instances stop wazuh-server wazuh-linux wazuh-windows --zone="$ZONE"
