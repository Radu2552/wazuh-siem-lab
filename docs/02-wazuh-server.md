# 2. Wazuh server (all-in-one)

On `wazuh-server` I used the official installation assistant. With `-a` it installs every central component on one machine:

- **Wazuh indexer**: stores and indexes the alerts (based on OpenSearch).
- **Wazuh manager**: receives agent data and applies the detection rules.
- **Filebeat**: ships alerts from the manager to the indexer.
- **Wazuh dashboard**: the web interface.

## Install

```bash
sudo apt update && sudo apt install -y curl
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

> Use the exact version in the URL (`4.14`). The generic `4.x` path returns an XML error page instead of the script. See [troubleshooting #3](06-troubleshooting.md#3-the-installer-is-an-xml-error-page).

The installation took about 6 minutes. At the end it prints:

```
INFO: --- Summary ---
INFO: You can access the web interface https://<SERVER_IP>:443
    User: admin
    Password: <generated password>
INFO: Installation finished.
```

Save the password. If you lose it, it is stored in the install archive:

```bash
sudo tar -O -xvf wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt
```

## Open the dashboard

Browse to `https://<SERVER_EXTERNAL_IP>` and accept the self-signed certificate warning. Log in as `admin`.

On my first login, the dashboard showed index pattern timeouts because the indexer was still starting. Waiting a couple of minutes and refreshing fixed it. See [troubleshooting #4](06-troubleshooting.md#4-index-pattern-timeout-on-the-first-dashboard-load).

## Health checks

```bash
systemctl status wazuh-indexer wazuh-manager wazuh-dashboard filebeat --no-pager
curl -k -u admin:<PASSWORD> "https://localhost:9200/_cluster/health?pretty"
```

The cluster status should be `green` or `yellow`.

Next: [Install the Linux agent →](03-linux-agent.md)
