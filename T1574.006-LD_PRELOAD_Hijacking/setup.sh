#!/bin/bash
# T1574.006 – LD_PRELOAD Hijacking | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: gcc, sudo (pre-installed via deps.sh)
set -euo pipefail
PLAYER="player"; PASS="Player@123"
FLAG="HACKTIFY{LD_PRELOAD_HIJACK_$(hostname | sha256sum | cut -c1-8)}"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
SUDOERS_FILE="/etc/sudoers.d/challenge-ldpreload"
cat > "${SUDOERS_FILE}" <<EOF
# T1574.006 Challenge
Defaults env_keep += "LD_PRELOAD"
${PLAYER} ALL=(ALL) NOPASSWD: /usr/bin/find
EOF
chmod 440 "${SUDOERS_FILE}"
visudo -c -q || { echo "[-] sudoers syntax error"; rm -f "${SUDOERS_FILE}"; exit 1; }
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "${SCRIPT_DIR}/privesc_preload.c" ] || { echo "[-] privesc_preload.c missing"; exit 1; }
cp "${SCRIPT_DIR}/privesc_preload.c" /home/${PLAYER}/privesc_preload.c
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/privesc_preload.c
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt
cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1574.006 LD_PRELOAD Hijacking Challenge ===
Login  : player / Player@123
Goal   : Escalate to root and read /root/.challenge/flag.txt
Hints  : 1. sudo -l  2. Are env vars preserved?  3. ~/privesc_preload.c
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt
echo "[+] T1574.006 setup complete."
