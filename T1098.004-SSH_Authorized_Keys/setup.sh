#!/bin/bash
# T1098.004 – SSH Authorized Keys Manipulation | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: openssh-server (pre-installed via deps.sh)
set -euo pipefail
PLAYER="player"
PASS="Player@123"
FLAG="HACKTIFY{SSH_AUTHKEYS_PRIVESC_$(hostname | sha256sum | cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

mkdir -p /root/.ssh && chmod 700 /root/.ssh
touch /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys

# VULNERABILITY: world-writable dir that a root cron reads .pub files from
mkdir -p /opt/admin-tools
chmod 777 /opt/admin-tools

cat > /etc/cron.d/admin-pubkey-sync <<'CRONEOF'
# Admin pubkey sync – runs as root every 2 minutes
*/2 * * * * root find /opt/admin-tools -name "*.pub" -exec bash -c 'cat "$1" >> /root/.ssh/authorized_keys' _ {} \;
CRONEOF
chmod 644 /etc/cron.d/admin-pubkey-sync

sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
systemctl restart ssh 2>/dev/null || service ssh restart 2>/dev/null || true

mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt

cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1098.004 SSH Authorized Keys Challenge ===
Login  : player / Player@123
Goal   : Gain root SSH access and read /root/.challenge/flag.txt
Hint   : An automated process runs as root and processes files from a shared directory.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1098.004 setup complete. Cron syncs pubkeys every 2 min."
