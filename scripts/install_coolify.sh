#!/bin/bash

# Update and install dependencies
apt-get update
apt-get install -y curl openssh-server iptables-persistent

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Configure Firewall for OCI (allowing common Coolify ports)
iptables -I INPUT 6 -p tcp --dport 22 -j ACCEPT
iptables -I INPUT 6 -p tcp --dport 80 -j ACCEPT
iptables -I INPUT 6 -p tcp --dport 443 -j ACCEPT
iptables -I INPUT 6 -p tcp --dport 8000 -j ACCEPT
netfilter-persistent save

# Pre-authorize Coolify Public Key (Self-Host)
# This key is often needed for Coolify to manage the host machine
COOLIFY_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO4vW/EZR7jbbnQL8lzDtY7IVVFrh49bwpiaLNuZcHOY"
mkdir -p /home/ubuntu/.ssh
echo "$COOLIFY_KEY" >> /home/ubuntu/.ssh/authorized_keys
chown -R ubuntu:ubuntu /home/ubuntu/.ssh
chmod 700 /home/ubuntu/.ssh
chmod 600 /home/ubuntu/.ssh/authorized_keys

# Install Coolify
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | bash
