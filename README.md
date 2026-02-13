# Coolify on OCI Free Tier (ARM A1.Flex)

Project to deploy a self-hosted [Coolify](https://coolify.io/) instance on Oracle Cloud Infrastructure (OCI).

## Infrastructure Features
- **Instance**: `VM.Standard.A1.Flex` (4 OCPUs, 24GB RAM)
- **OS**: Ubuntu 22.04 Minimal
- **Automated Setup**: Docker & Coolify installation via `scripts/install_coolify.sh`.
- **Firewall**: Ports 22, 80, 443, and 8000 are automatically opened.

## Prerequisites
- A valid OCI account (Free Tier available).
- Local OCI CLI configured (`~/.oci/config`).
- Terraform installed.

## Deployment

1.  **Initialize**:
    ```bash
    terraform init
    ```

2.  **Apply**:
    ```bash
    terraform apply
    ```

## SSH Login (Workaround)
If you have multiple SSH keys in your agent, you might encounter "Too many authentication failures". Use this command to force the correct key:

```bash
ssh -o IdentitiesOnly=yes -i ~/.ssh/id_rsa ubuntu@<INSTANCE_PUBLIC_IP>
```

## Coolify "This Machine" Setup
When setting up Coolify for the first time:
1. Access the UI at `http://<INSTANCE_PUBLIC_IP>:8000`.
2. Select **"This Machine"** (Localhost).
3. If you get a "Permission denied" or "Server not reachable" error:
   - Ensure the user is set to `ubuntu`.
   - Ensure the Coolify Public Key (shown in the UI) is added to `~/.ssh/authorized_keys` on the VM.
   - The installer script already includes one known Coolify key, but if yours is different, run:
     ```bash
     echo "<YOUR_COOLIFY_PUBLIC_KEY>" >> ~/.ssh/authorized_keys
     ```

## Useful Commands
- **Monitor Installation**: `tail -f /var/log/cloud-init-output.log`
- **Check Docker Status**: `sudo systemctl status docker`
- **Restart Coolify**: `sudo docker restart coolify`
