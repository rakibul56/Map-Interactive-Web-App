#!/usr/bin/env bash
# ------------------------------------------------------------------
# One-time setup of a fresh Ubuntu 22.04/24.04 server to host this app.
# Run as root (or with sudo):  sudo bash scripts/setup-ubuntu-server.sh
#
# What it teaches / does:
#   1. System updates + unattended security upgrades
#   2. A non-root "deploy" user with sudo (never operate as root daily)
#   3. Basic SSH hardening (no root login, no password auth)
#   4. UFW firewall: allow only SSH + HTTP/HTTPS
#   5. fail2ban: ban IPs that brute-force SSH
#   6. Docker Engine + compose plugin
#
# Read docs/01-linux-basics.md alongside this script — every block is
# an exercise there. Idempotent: safe to re-run.
# ------------------------------------------------------------------
set -euo pipefail
# set -e  -> exit on first error
# set -u  -> error on undefined variables
# set -o pipefail -> a failing command in a pipe fails the whole pipe

DEPLOY_USER="${DEPLOY_USER:-deploy}"

if [[ $EUID -ne 0 ]]; then
  echo "ERROR: run as root, e.g.  sudo bash $0" >&2
  exit 1
fi

echo "==> 1/6 System update"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y
apt-get install -y curl git ufw fail2ban unattended-upgrades ca-certificates gnupg

echo "==> Enabling unattended security upgrades"
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> 2/6 Creating non-root user: ${DEPLOY_USER}"
if ! id -u "${DEPLOY_USER}" &>/dev/null; then
  adduser --disabled-password --gecos "" "${DEPLOY_USER}"
  usermod -aG sudo "${DEPLOY_USER}"
  # Copy root's authorized SSH keys so you can log in as deploy
  if [[ -f /root/.ssh/authorized_keys ]]; then
    mkdir -p "/home/${DEPLOY_USER}/.ssh"
    cp /root/.ssh/authorized_keys "/home/${DEPLOY_USER}/.ssh/"
    chown -R "${DEPLOY_USER}:${DEPLOY_USER}" "/home/${DEPLOY_USER}/.ssh"
    chmod 700 "/home/${DEPLOY_USER}/.ssh"
    chmod 600 "/home/${DEPLOY_USER}/.ssh/authorized_keys"
  fi
else
  echo "    user already exists — skipping"
fi

echo "==> 3/6 SSH hardening (drop-in config)"
# Drop-in files under sshd_config.d/ override the main config without
# editing it — easier to audit and to undo.
cat > /etc/ssh/sshd_config.d/90-hardening.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
EOF
sshd -t && systemctl reload ssh || systemctl reload sshd
echo "    WARNING: password login is now disabled — make sure your SSH key works!"

echo "==> 4/6 Firewall (UFW)"
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
ufw status verbose

echo "==> 5/6 fail2ban"
cat > /etc/fail2ban/jail.local <<'EOF'
[sshd]
enabled = true
maxretry = 5
bantime = 1h
EOF
systemctl enable --now fail2ban

echo "==> 6/6 Docker Engine"
if ! command -v docker &>/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    > /etc/apt/sources.list.d/docker.list
  apt-get update -y
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
else
  echo "    docker already installed — skipping"
fi
usermod -aG docker "${DEPLOY_USER}"

echo
echo "DONE. Next steps:"
echo "  1. Log in as ${DEPLOY_USER}:  ssh ${DEPLOY_USER}@<server-ip>"
echo "  2. git clone the repo, cp .env.example .env"
echo "  3. docker compose up -d"
echo "  4. Install the systemd unit + logrotate config from deploy/ (see docs/05-monitoring-logging.md)"
