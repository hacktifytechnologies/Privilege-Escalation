#!/bin/bash
# T1543.002 – Systemd Service Weak File Permissions | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: systemd (pre-installed)
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{SYSTEMD_WRITABLE_BIN_$(hostname | sha256sum | cut -c1-8)}"
SVC_BIN="/opt/maintenance/cleanup.sh"; SVC_NAME="maintenance-cleanup"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
mkdir -p /opt/maintenance
cat > "${SVC_BIN}" <<'SVCEOF'
#!/bin/bash
find /tmp -maxdepth 1 -type f -mtime +7 -delete 2>/dev/null
echo "Cleanup: $(date)" >> /var/log/maintenance.log
SVCEOF
chmod 0777 "${SVC_BIN}"; chown root:root "${SVC_BIN}"
cat > "/etc/systemd/system/${SVC_NAME}.service" <<UNITEOF
[Unit]
Description=Maintenance Cleanup Service
After=network.target
[Service]
Type=oneshot
ExecStart=${SVC_BIN}
User=root
[Install]
WantedBy=multi-user.target
UNITEOF
systemctl daemon-reload
systemctl enable "${SVC_NAME}.service" 2>/dev/null || true
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt
cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1543.002 Systemd Service Abuse ===
Login : player / Player@123
Goal  : Escalate to root, read /root/.challenge/flag.txt
Hint  : Inspect systemd services for weak file permissions on their ExecStart binaries.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1543.002 setup complete."
