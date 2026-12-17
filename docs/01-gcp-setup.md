# 1. Google Cloud setup

All three VMs live in the `default` VPC network, zone `europe-west3-a` (Frankfurt). The default network already has the `default-allow-internal` rule, so the agents can reach the manager on ports 1514/1515 without extra rules.

## Prerequisites

- A Google Cloud project with billing enabled.
  > **Note:** Windows VMs are **not** available on the free trial. You have to upgrade to a full account (your free credits are kept). See [troubleshooting #2](06-troubleshooting.md#2-windows-vms-are-not-included-in-the-free-trial).
- The [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) (`gcloud`), logged in with `gcloud auth login` and a default project set.

## Create the VMs

The script [`scripts/gcp/create-vms.sh`](../scripts/gcp/create-vms.sh) runs these commands:

```bash
gcloud compute instances create wazuh-server --zone=europe-west3-a \
  --machine-type=e2-standard-2 --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud --boot-disk-size=50GB --tags=wazuh-server

gcloud compute instances create wazuh-linux --zone=europe-west3-a \
  --machine-type=e2-small --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud --boot-disk-size=20GB

gcloud compute instances create wazuh-windows --zone=europe-west3-a \
  --machine-type=e2-medium --image-family=windows-2022 \
  --image-project=windows-cloud --boot-disk-size=50GB
```

Sizing notes:

- The server runs the indexer (OpenSearch), which needs memory. **8 GB RAM** (e2-standard-2) worked well; below ~4 GB the indexer may not start.
- The warnings about disks under 200 GB and about the disk being larger than the image are harmless. Ubuntu grows the root partition automatically on first boot.

## Open the dashboard to your IP only

```bash
gcloud compute firewall-rules create allow-wazuh-dashboard --allow=tcp:443 \
  --target-tags=wazuh-server --source-ranges=$(curl -s ifconfig.me)/32
```

If your public IP changes (another network), update the rule:

```bash
gcloud compute firewall-rules update allow-wazuh-dashboard \
  --source-ranges=$(curl -s ifconfig.me)/32
```

## Get the IPs

```bash
gcloud compute instances list
```

- **INTERNAL_IP** of `wazuh-server` → used by the agents.
- **EXTERNAL_IP** of `wazuh-server` → used in your browser for the dashboard.

## Connect to the VMs

```bash
gcloud compute ssh wazuh-server --zone=europe-west3-a
gcloud compute ssh wazuh-linux  --zone=europe-west3-a
```

For Windows, generate a password and connect over RDP (on macOS I used the **Windows App** from the App Store):

```bash
gcloud compute reset-windows-password wazuh-windows --zone=europe-west3-a --user=student
```

Next: [Install the Wazuh server →](02-wazuh-server.md)
