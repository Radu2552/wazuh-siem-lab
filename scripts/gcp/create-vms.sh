#!/usr/bin/env bash
# Creates the three lab VMs and a firewall rule that opens the dashboard (443) to your public IP only.
set -euo pipefail
ZONE="${ZONE:-europe-west3-a}"

gcloud compute instances create wazuh-server --zone="$ZONE" \
  --machine-type=e2-standard-2 --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud --boot-disk-size=50GB --tags=wazuh-server

gcloud compute instances create wazuh-linux --zone="$ZONE" \
  --machine-type=e2-small --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud --boot-disk-size=20GB

# Requires a full (non free-trial) billing account
gcloud compute instances create wazuh-windows --zone="$ZONE" \
  --machine-type=e2-medium --image-family=windows-2022 \
  --image-project=windows-cloud --boot-disk-size=50GB

gcloud compute firewall-rules create allow-wazuh-dashboard --allow=tcp:443 \
  --target-tags=wazuh-server --source-ranges="$(curl -s ifconfig.me)/32"

gcloud compute instances list
