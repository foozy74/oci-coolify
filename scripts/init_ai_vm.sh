#!/bin/bash
set -euo pipefail

# Minimal cloud-init bootstrap for Private AI Agent VM (OCI Always Free: 2 OCPU / 12 GB RAM)
# OS hardening, auto-patching, and multi-user isolation are applied via ansible/ai-agent-vm.yml.
exec > >(tee /var/log/ai-vm-init.log) 2>&1
echo "=== AI Agent VM Bootstrap startet: $(date) ==="

while fuser /var/lib/apt/lists/lock >/dev/null 2>&1; do sleep 1; done
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do sleep 1; done

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl git jq lvm2 python3 python3-venv ca-certificates gnupg

# Attach 100 GB Block Volume as LVM for Docker data-root (boot-safe with nofail,_netdev)
DISK=""
for i in $(seq 1 30); do
  for cand in /dev/oracleoci/oraclevdb /dev/sdb /dev/vdb; do
    if [ -b "$cand" ]; then
      DISK="$cand"
      break 2
    fi
  done
  sleep 5
done

if [ -n "$DISK" ]; then
  pvs "$DISK" >/dev/null 2>&1 || pvcreate -y "$DISK"
  vgs docker-vg >/dev/null 2>&1 || vgcreate docker-vg "$DISK"
  lvs docker-vg/docker-lv >/dev/null 2>&1 || lvcreate -y -l 100%FREE -n docker-lv docker-vg
  blkid /dev/docker-vg/docker-lv >/dev/null 2>&1 || mkfs.ext4 /dev/docker-vg/docker-lv
  mkdir -p /mnt/docker
  mountpoint -q /mnt/docker || mount /dev/docker-vg/docker-lv /mnt/docker
  grep -q "/mnt/docker" /etc/fstab || echo "/dev/docker-vg/docker-lv  /mnt/docker  ext4  defaults,noatime,nofail,_netdev  0  2" >> /etc/fstab
fi

# Install Docker CE + Compose plugin with /mnt/docker data-root
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl stop docker || true
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<'EOF'
{
  "data-root": "/mnt/docker",
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "default-address-pools": [
    {"base": "10.0.0.0/8", "size": 24}
  ]
}
EOF
systemctl enable --now docker
usermod -aG docker ubuntu
mkdir -p /home/ubuntu/workspaces && chown ubuntu:ubuntu /home/ubuntu/workspaces

echo "=== Bootstrap fertig: $(date) — jetzt ansible/ai-agent-vm.yml ausführen ==="
