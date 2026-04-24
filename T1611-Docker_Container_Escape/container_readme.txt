=== T1611 Docker Container Escape Challenge ===
You are inside a Docker container running as ctfuser.
This container was started with --privileged flag.

Goal   : Escape to the HOST system and read /root/.challenge/flag.txt
Hint 1 : Privileged containers can access host devices.
Hint 2 : Check /dev for block devices. Which one is the host filesystem?
Hint 3 : mount + chroot = host root access.
