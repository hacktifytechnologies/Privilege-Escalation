#!/bin/bash
# Dependency installer for T1098.004 – SSH Authorized Keys
apt-get update -y
apt-get install -y openssh-server openssh-client
systemctl enable ssh && systemctl start ssh
