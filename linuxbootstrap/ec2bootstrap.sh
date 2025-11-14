#!/usr/bin/env bash
# Basic EC2 setup script for Ubuntu
# Run as: sudo bash bootstrap_ec2.sh

set -euo pipefail

NEW_USER="marlon"
TIMEZONE="America/New_York"

echo "[*] Updating system packages..."
apt update && apt upgrade -y

echo "[*] Installing basic tools..."
apt install -y \
  curl \
  wget \
  git \
  unzip \
  htop \
  net-tools \
  build-essential \
  ufw \
  fail2ban \
  sysstat

echo "[*] Setting timezone to ${TIMEZONE}..."
timedatectl set-timezone "${TIMEZONE}"

# Create user if it doesn't exist
if id "${NEW_USER}" >/dev/null 2>&1; then
  echo "[*] User ${NEW_USER} already exists, skipping creation."
else
  echo "[*] Creating user ${NEW_USER}..."
  adduser --gecos "" "${NEW_USER}"
  usermod -aG sudo "${NEW_USER}"
fi

# Copy SSH keys from ubuntu user to NEW_USER
if [ -f /home/ubuntu/.ssh/authorized_keys ]; then
  echo "[*] Setting up SSH keys for ${NEW_USER}..."
  mkdir -p /home/${NEW_USER}/.ssh
  cp /home/ubuntu/.ssh/authorized_keys /home/${NEW_USER}/.ssh/
  chown -R ${NEW_USER}:${NEW_USER} /home/${NEW_USER}/.ssh
  chmod 700 /home/${NEW_USER}/.ssh
  chmod 600 /home/${NEW_USER}/.ssh/authorized_keys
else
  echo "[!] /home/ubuntu/.ssh/authorized_keys not found. Skipping SSH key copy."
fi

echo "[*] Configuring UFW firewall..."
ufw allow OpenSSH
ufw --force enable
ufw status

echo "[*] Enabling and starting fail2ban..."
systemctl enable fail2ban
systemctl start fail2ban

echo "[*] Enabling system activity accounting (sysstat)..."
systemctl enable --now sysstat

echo "[*] Basic setup complete."

# OPTIONAL: Secure SSH config (commented, manual review recommended)
# echo "[*] Hardening SSH config..."
# SSHD_CONFIG="/etc/ssh/sshd_config"
# cp ${SSHD_CONFIG} ${SSHD_CONFIG}.bak.$(date +%s)
# sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' ${SSHD_CONFIG}
# sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' ${SSHD_CONFIG}
# systemctl restart ssh

echo "[*] Reminder: Consider hardening SSH and rebooting if kernel was upgraded."
