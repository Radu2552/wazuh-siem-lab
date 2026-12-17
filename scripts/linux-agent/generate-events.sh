#!/usr/bin/env bash
# Generates test security events on the Linux agent. Run as root, on a LAB machine only.
set -uo pipefail

echo "[1/3] Failed SSH logins with a non-existent user (rule 5710). Press Enter at each password prompt."
for i in 1 2 3 4 5 6; do
  ssh -o StrictHostKeyChecking=no -o PreferredAuthentications=password userfals@localhost exit
done

echo "[2/3] Modifying a monitored file (File Integrity Monitoring)"
echo "# wazuh lab test" >> /etc/hosts

echo "[3/3] Creating a new local user (rules 5901/5902)"
useradd testlinux || true

echo "Done. Check Threat Hunting in the dashboard in 2-3 minutes."
