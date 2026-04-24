# T1611 – Docker Container Escape | Assessment Questions

## MCQ 1
Inside the privileged container, `cat /proc/1/status | grep CapEff` shows
`CapEff: 0000003fffffffff`. This means:

A) The process has no effective capabilities (0x0 = none)
B) The process has all 64 Linux capabilities enabled  ✅
C) The process is running as a non-root user with standard capabilities
D) The container has SELinux enforcing mode active

## MCQ 2
The escape exploits `--privileged` by mounting a host block device. Which Linux
capability is the minimum required to mount arbitrary block devices?

A) `CAP_NET_ADMIN`
B) `CAP_SYS_PTRACE`
C) `CAP_SYS_ADMIN`  ✅
D) `CAP_DAC_OVERRIDE`

## MCQ 3
After mounting the host filesystem at `/mnt/host` inside the container,
`chroot /mnt/host /bin/bash` is used. What does `chroot` change?

A) The network namespace so the shell sees host networking
B) The apparent root directory to `/mnt/host` for the new shell  ✅
C) The user ID of the shell to match the host's root user
D) The PID namespace so the shell inherits host process IDs

## Fill in the Blank 1
The Docker run flag that grants ALL capabilities and disables security
restrictions (seccomp, AppArmor, SELinux) is:

**Answer:** `--privileged`

## Fill in the Blank 2
The path to the Docker control socket (which, if bind-mounted into a container,
allows spawning new containers with host mounts) is:

**Answer:** `/var/run/docker.sock`
