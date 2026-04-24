# Privilege-Escalation – Hacktify Technologies Red Team Challenges
## MITRE ATT&CK TA0004 – Privilege Escalation

This repository contains 20 red team challenges, each covering a unique
MITRE ATT&CK Privilege Escalation sub-technique.

---

## Repository Structure

```
Privilege-Escalation/
├── T1548.001-SUID-SGID-Abuse/          Linux  | Intermediate
├── T1548.002-UAC-Bypass/               Windows| Intermediate
├── T1548.003-Sudo-Misconfiguration/    Linux  | Intermediate
├── T1134.001-Token-Impersonation/      Windows| Hard
├── T1098.004-SSH-Authorized-Keys/      Linux  | Intermediate
├── T1543.002-Systemd-Service-Abuse/    Linux  | Intermediate
├── T1543.003-Windows-Service-Binary/   Windows| Hard
├── T1546.003-WMI-Event-Subscription/  Windows| Hard
├── T1546.004-Bash-Profile-Modification/Linux  | Intermediate
├── T1546.008-Sticky-Keys-Backdoor/    Windows| Intermediate
├── T1068-Kernel-Exploit/               Linux  | Expert
├── T1574.001-DLL-Hijacking/            Windows| Hard
├── T1574.006-LD-PRELOAD-Hijacking/    Linux  | Hard
├── T1574.009-Unquoted-Service-Path/   Windows| Intermediate
├── T1574.011-Service-Registry-Permissions/ Windows| Hard
├── T1055.001-DLL-Injection/            Windows| Expert
├── T1053.003-Cron-Job-Abuse/          Linux  | Intermediate
├── T1053.005-Scheduled-Task-Abuse/    Windows| Intermediate
├── T1611-Docker-Container-Escape/     Linux  | Expert
└── T1484.001-Group-Policy-Modification/ Windows| Expert
```

## Files in Each Challenge Folder

| File | Description |
|------|-------------|
| `setup.sh` / `setup.ps1` | Main challenge setup script (run via Caldera) |
| `deps.sh` / `deps.ps1` | Dependency installer (run ONCE before snapshot) |
| `solution.md` | Complete red team walkthrough |
| `caldera.yml` | Caldera MITRE ATT&CK ability YAML |
| `questions.md` | 5 assessment questions (3 MCQ + 2 Fill-in-Blank) |
| Additional files | Source code, Dockerfiles, payloads per challenge |

## Workflow

1. **Prepare Base Machine:** Run `deps.sh` / `deps.ps1` on the base VM.
2. **Take Snapshot:** Snapshot the clean dependency-installed state.
3. **Deploy Challenge:** Use Caldera ability (caldera.yml) to git clone + run setup.
4. **Player Solves:** Follow `solution.md` as the answer guide.
5. **Assess:** Use `questions.md` for MCQ and Fill-in-Blank evaluation.

## Dependency Summary

| OS | Packages Required |
|----|-------------------|
| Linux | `build-essential gcc python3 docker.io openssh-server sudo cron` |
| Windows | `git MinGW-w64` (for C compilation) – all others built-in |

---
Maintained by Hacktify Technologies | MITRE ATT&CK TA0004
