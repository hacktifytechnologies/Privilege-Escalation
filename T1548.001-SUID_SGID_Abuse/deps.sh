#!/bin/bash
# Dependency installer for T1548.001 – SUID/SGID Abuse
# Run ONCE on base image before snapshot.
apt-get update -y
apt-get install -y build-essential gcc binutils file
