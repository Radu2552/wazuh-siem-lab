# 7. Costs, stopping and cleaning up

## While running

All three VMs together cost roughly **$0.25 per hour**. The Windows VM is the most expensive part because of its license.

## When stopped

A stopped VM does not bill CPU, RAM or the Windows license. You still pay for the **persistent disks**: 120 GB of `pd-standard` is roughly **$5–6 per month**.

```bash
# Stop
./scripts/gcp/stop-vms.sh

# Start again (server first, give it 2–3 minutes)
./scripts/gcp/start-vms.sh
```

After a restart:

- The server's **external IP changes**; get the new one with `gcloud compute instances list`.
- Internal IPs stay the same, so the agents reconnect on their own.
- If you are on a different network, update the dashboard firewall rule (see [GCP setup](01-gcp-setup.md#open-the-dashboard-to-your-ip-only)).

## Delete everything

> This permanently deletes the VMs and their disks.

```bash
./scripts/gcp/delete-all.sh
```
