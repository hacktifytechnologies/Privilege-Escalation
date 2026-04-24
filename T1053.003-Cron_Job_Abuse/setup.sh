#!/bin/bash
# T1053.003 – Cron Job Abuse | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: cron, bash (pre-installed via deps.sh)
set -euo pipefail

PLAYER="player"
PASS="Player@123"
FLAG="HACKTIFY{CRON_WORLD_WRITABLE_$(hostname | sha256sum | cut -c1-8)}"
CRON_SCRIPT="/opt/syscheck/healthcheck.sh"

id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Create world-writable script executed by root cron
mkdir -p /opt/syscheck
cat > "${CRON_SCRIPT}" <<'HEOF'
#!/bin/bash
# System health check – runs as root
df -h >> /var/log/healthcheck.log 2>&1
echo "Health check: $(date)" >> /var/log/healthcheck.log
HEOF
chmod 0777 "${CRON_SCRIPT}"   # VULNERABLE: world-writable
chown root:root "${CRON_SCRIPT}"

# Root cron entry – runs every 2 minutes
cat > /etc/cron.d/syscheck <<'CEOF'
# System health check – runs as root every 2 minutes
*/2 * * * * root /opt/syscheck/healthcheck.sh
CEOF
chmod 644 /etc/cron.d/syscheck

# Flag
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt

cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1053.003 Cron Job Abuse Challenge ===
Login  : player / Player@123
Goal   : Escalate to root and read /root/.challenge/flag.txt
Hint   : Check /etc/cron.d/ for scheduled root jobs.
         Inspect the permissions on scripts they execute.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt

echo "[+] T1053.003 setup complete. Cron fires every 2 min."
