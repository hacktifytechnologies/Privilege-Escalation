#!/bin/bash
# T1548.003 – Sudo Misconfiguration | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: sudo, python3 (pre-installed via deps.sh)
set -euo pipefail
PLAYER="player"
PASS="Player@123"
FLAG="HACKTIFY{SUDO_NOPASSWD_PYTHON3_$(hostname | sha256sum | cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
SUDOERS_FILE="/etc/sudoers.d/challenge-player"
cat > "${SUDOERS_FILE}" <<EOF
# T1548.003 Challenge – intentionally misconfigured
${PLAYER} ALL=(ALL) NOPASSWD: /usr/bin/python3
EOF
chmod 440 "${SUDOERS_FILE}"
visudo -c -q || { echo "[-] sudoers syntax error"; rm -f "${SUDOERS_FILE}"; exit 1; }
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt
cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1548.003 Sudo Misconfiguration Challenge ===
Login : player / Player@123
Goal  : Escalate to root and read /root/.challenge/flag.txt
Hint  : What can you run as root without a password?
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1548.003 setup complete."
