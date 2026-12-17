#!/usr/bin/env bash
# Starts the server first, then the agents. The server's external IP changes after a restart.
set -euo pipefail
ZONE="${ZONE:-europe-west3-a}"
gcloud compute instances start wazuh-server --zone="$ZONE"
gcloud compute instances start wazuh-linux wazuh-windows --zone="$ZONE"
gcloud compute instances list --filter="name~^wazuh-"
