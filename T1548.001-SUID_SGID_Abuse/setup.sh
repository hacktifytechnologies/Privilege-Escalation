#!/bin/bash
# T1548.001 – SUID/SGID Abuse | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: gcc (pre-installed via deps.sh)
set -euo pipefail
CHDIR="/opt/suid-challenge"
PLAYER="player"
PASS="Player@123"
FLAG="HACKTIFY{SUID_PATH_INJECTION_$(hostname | sha256sum | cut -c1-8)}"
mkdir -p "${CHDIR}/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "${SCRIPT_DIR}/vuln_suid.c" ] || { echo "[-] vuln_suid.c missing"; exit 1; }
gcc -o "${CHDIR}/bin/suid_maintenance" "${SCRIPT_DIR}/vuln_suid.c"
chown root:root "${CHDIR}/bin/suid_maintenance"
chmod 4755       "${CHDIR}/bin/suid_maintenance"
id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt
cat > "${CHDIR}/README.txt" <<'EOF'
=== T1548.001 SUID/SGID Abuse Challenge ===
Login : player / Player@123
Goal  : Read /root/.challenge/flag.txt
Hint  : Enumerate SUID binaries. What commands do they call?
EOF
chmod 644 "${CHDIR}/README.txt"
echo "[+] T1548.001 setup complete."
