#!/bin/bash
# Master Dependency Installer – ALL Linux Privilege Escalation Challenges
# Run ONCE on the base Ubuntu 22.04 / 24.04 machine before taking snapshot.
# Installs ALL packages needed by every Linux challenge setup script.
set -euo pipefail

echo "[*] Installing master dependencies for all Linux PE challenges..."
apt-get update -y
apt-get install -y \
    build-essential gcc g++ binutils gdb \
    python3 python3-pip \
    sudo cron \
    openssh-server openssh-client \
    docker.io \
    bash bash-completion \
    file strings curl wget \
    net-tools procps \
    systemd \
    git

# Enable & start required services
systemctl enable ssh    && systemctl start ssh    2>/dev/null || true
systemctl enable cron   && systemctl start cron   2>/dev/null || true
systemctl enable docker && systemctl start docker 2>/dev/null || true

echo "[+] All Linux dependencies installed. Take snapshot now."
