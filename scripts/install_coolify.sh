#!/bin/bash
set -e

# Logging
exec > >(tee /var/log/coolify-install.log) 2>&1
echo "=== Coolify Installation startet: $(date) ==="

# ─── System Update ───────────────────────────────────────
apt-get update -y
apt-get upgrade -y
apt-get install -y \
  curl \
  wget \
  git \
  lvm2 \
  apt-transport-https \
  ca-certificates \
  gnupg \
  software-properties-common

# ─── LVM einrichten ──────────────────────────────────────
echo "=== LVM Setup startet ==="

# Warten bis die Disk verfügbar ist
DISK=""
for i in {1..30}; do
  # OCI Block Volume erscheint als sdb oder vdb
  if [ -b "/dev/sdb" ]; then
    DISK="/dev/sdb"
    break
  elif [ -b "/dev/vdb" ]; then
    DISK="/dev/vdb"
    break
  elif [ -b "/dev/oracleoci/oraclevdb" ]; then
    DISK="/dev/oracleoci/oraclevdb"
    break
  fi
  echo "Warte auf Disk... Versuch $i/30"
  sleep 10
done

if [ -z "$DISK" ]; then
  echo "FEHLER: Keine zusätzliche Disk gefunden!"
  exit 1
fi

echo "Disk gefunden: $DISK"

# Physical Volume
pvcreate $DISK

# Volume Group
vgcreate docker-vg $DISK

# Logical Volume (Größe aus Terraform Variable)
lvcreate -L ${docker_lv_size_gb}G -n docker-lv docker-vg

# Formatieren
mkfs.ext4 /dev/docker-vg/docker-lv

# Mount Punkt
mkdir -p /mnt/docker

# Mounten
mount /dev/docker-vg/docker-lv /mnt/docker

# fstab eintragen für Persistenz nach Reboot
echo "/dev/docker-vg/docker-lv  /mnt/docker  ext4  defaults  0  2" >> /etc/fstab

echo "=== LVM Setup abgeschlossen ==="
echo "Disk: $DISK"
df -h /mnt/docker

# ─── Docker installieren ─────────────────────────────────
echo "=== Docker Installation ==="

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# ─── Docker auf LVM Disk konfigurieren ───────────────────
echo "=== Docker Data Root auf LVM setzen ==="

mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<EOF
{
  "data-root": "/mnt/docker",
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF

systemctl enable docker
systemctl start docker

# Prüfen ob Docker Root korrekt gesetzt ist
DOCKER_ROOT=$(docker info | grep "Docker Root Dir" | awk '{print $4}')
echo "Docker Root Dir: $DOCKER_ROOT"

if [ "$DOCKER_ROOT" != "/mnt/docker" ]; then
  echo "FEHLER: Docker Root nicht korrekt gesetzt!"
  exit 1
fi

echo "=== Docker korrekt auf LVM konfiguriert ==="

# ─── Coolify installieren ────────────────────────────────
echo "=== Coolify Installation ==="

curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash

echo "=== Installation abgeschlossen: $(date) ==="
echo "Coolify URL: http://$(curl -s ifconfig.me):8000"
