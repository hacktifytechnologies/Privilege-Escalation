#!/bin/bash
# Dependency installer for T1611 – Docker Container Escape
apt-get update -y
apt-get install -y docker.io curl
systemctl enable docker && systemctl start docker
usermod -aG docker player 2>/dev/null || true
