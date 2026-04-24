#!/bin/bash
# Dependency installer for T1053.003 – Cron Job Abuse
apt-get update -y
apt-get install -y cron bash
systemctl enable cron && systemctl start cron
