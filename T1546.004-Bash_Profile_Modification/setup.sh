#!/bin/bash
# T1546.004 – Bash Profile Modification | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: bash (pre-installed)
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{BASH_PROFILE_MODIFICATION_$(hostname | sha256sum | cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

cat > /opt/admin-backup.sh <<'BKEOF'
#!/bin/bash
# Admin backup – sources player's profile for env vars (MISCONFIGURED)
source /home/player/.bash_profile 2>/dev/null
tar czf /var/backup/player-home-$(date +%Y%m%d).tar.gz /home/player/ 2>/dev/null
echo "Backup done: $(date)" >> /var/log/admin-backup.log
BKEOF
chmod 700 /opt/admin-backup.sh; chown root:root /opt/admin-backup.sh

cat > /etc/cron.d/admin-backup <<'CEOF'
# Admin backup cron – runs as root every 3 minutes
*/3 * * * * root /opt/admin-backup.sh
CEOF
chmod 644 /etc/cron.d/admin-backup
mkdir -p /var/backup && chmod 750 /var/backup

cat > /home/${PLAYER}/.bash_profile <<'PEOF'
# Player's bash profile
export BACKUP_DIR=/var/backup
export EDITOR=nano
PEOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/.bash_profile
chmod 644 /home/${PLAYER}/.bash_profile

mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt
cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1546.004 Bash Profile Modification Challenge ===
Login  : player / Player@123
Goal   : Escalate to root and read /root/.challenge/flag.txt
Hint   : Root runs a script every 3 minutes. Check what that script sources.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1546.004 setup complete."
