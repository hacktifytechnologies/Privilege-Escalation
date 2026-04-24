#!/bin/bash
# T1611 – Docker Container Escape | Challenge Setup
# Ubuntu 22.04 / 24.04 | Deps: docker.io (pre-installed via deps.sh)
set -euo pipefail

PLAYER="player"
PASS="Player@123"
FLAG="HACKTIFY{DOCKER_PRIVILEGED_ESCAPE_$(hostname | sha256sum | cut -c1-8)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

id "${PLAYER}" &>/dev/null || { useradd -m -s /bin/bash "${PLAYER}"; echo "${PLAYER}:${PASS}" | chpasswd; }

# Add player to docker group
usermod -aG docker "${PLAYER}"

# Build the challenge Docker image
[ -f "${SCRIPT_DIR}/Dockerfile" ] || { echo "[-] Dockerfile missing"; exit 1; }
[ -f "${SCRIPT_DIR}/container_readme.txt" ] || { echo "[-] container_readme.txt missing"; exit 1; }

docker build -t challenge-privesc "${SCRIPT_DIR}/" 2>&1 | tail -5
echo "[+] Docker image 'challenge-privesc' built"

# Flag on HOST
mkdir -p /root/.challenge && chmod 700 /root/.challenge
echo "${FLAG}" > /root/.challenge/flag.txt && chmod 600 /root/.challenge/flag.txt

# Create a wrapper script player uses to enter the challenge container
cat > /home/${PLAYER}/start_challenge.sh <<'EOF'
#!/bin/bash
echo "[*] Starting challenge container (PRIVILEGED)..."
echo "[*] You will be placed inside the container as ctfuser."
echo "[*] Escape to the host and read /root/.challenge/flag.txt"
docker run --privileged --rm -it challenge-privesc /bin/bash
EOF
chmod +x /home/${PLAYER}/start_challenge.sh
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/start_challenge.sh

cat > /home/${PLAYER}/README.txt <<'EOF'
=== T1611 Docker Container Escape Challenge ===
Login  : player / Player@123
Goal   : Escape the Docker container to HOST and read /root/.challenge/flag.txt
Start  : Run ~/start_challenge.sh to enter the container
Hint   : --privileged containers can access ALL host devices.
EOF
chown ${PLAYER}:${PLAYER} /home/${PLAYER}/README.txt

echo "[+] T1611 setup complete."
echo "[+] Player starts challenge with: ~/start_challenge.sh"
