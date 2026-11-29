#!/bin/sh
# Recon en lecture seule. À exécuter EN SSH SUR LA TV, en root.
# Ne modifie rien. Voir docs/recon-findings.md pour un relevé de référence.

echo "=== HARDWARE ==="
cat /proc/cpuinfo | grep -E 'model name|Hardware|Revision' | sort -u

echo "=== MEMORY ==="
free -m

echo "=== STORAGE ==="
df -h

echo "=== DVB ==="
ls -la /dev/dvb* 2>&1

echo "=== NETWORK (listening) ==="
netstat -tlnp 2>/dev/null

echo "=== DISABLED PACKAGES ==="
sqlite3 /opt/dbspace/.pkgmgr_parser.db \
  "select app_id from package_app_info where app_disable='true';" 2>&1

echo "=== SYSTEMD: activating (crash loops) ==="
systemctl list-units --all --no-legend --plain | grep ' activating '

echo "=== SYSTEMD: failed ==="
systemctl list-units --all --no-legend --plain | grep ' failed '

echo "=== TOP CPU/MEM ==="
ps -eo pid,pcpu,rss,comm --sort=-pcpu | head -n 15
