#!/bin/sh
# Debloat réversible pour Samsung Tizen 5.0 (~1.8 Go RAM).
# À exécuter EN SSH SUR LA TV, en root. Voir docs/optimization-guide.md.
# Vérifié en pratique : persiste après reboot (pkgcmd -D --global).
#
# Usage:
#   sh debloat.sh            # désactive (garde l'EPG actif)
#   sh debloat.sh --epg-off  # désactive aussi slive-daemon/bms-service (EPG natif coupé)
#   sh debloat.sh --rollback # réactive tout ce qui a été désactivé via pkgcmd

set -e

APPS="
org.tizen.hbbtv
org.tizen.hbbtv-service
org.tizen.ambientapp
com.samsung.tv.ambient-support
com.samsung.tv.ambientfte
org.tizen.voice-app
org.tizen.voice-app-service
org.tizen.voice-client
org.tizen.stt-client
com.samsung.tv.farfieldvoice
com.samsung.tv.bixbycapsuleviewer
com.samsung.tv.mybixby
com.samsung.tv.voiceassistant-music
com.samsung.tv.csa
adplatform.ADPlayer
com.samsung.tizen.samsung-analytics
com.samsung.tv.csft-daemon
com.samsung.tv.csft-serviceapp
com.samsung.tv.tvplus
com.samsung.tv.billing-helper
com.samsung.tv.iot-service-home-cctv
com.samsung.tv.iot-service-notification
com.samsung.tv.iot-service-vhome
com.samsung.tv.mde-continuityagent
"

EPG_APPS="
com.samsung.tv.slive-daemon
org.tizen.bms-service
"

if [ "$1" = "--rollback" ]; then
  echo "Rollback: réactivation de tous les paquets désactivés..."
  for app in $(sqlite3 /opt/dbspace/.pkgmgr_parser.db \
    "select app_id from package_app_info where app_disable='true';"); do
    echo "Re-enabling: $app"
    pkgcmd -A --global -t app -n "$app"
  done
  exit 0
fi

LIST="$APPS"
if [ "$1" = "--epg-off" ]; then
  LIST="$APPS $EPG_APPS"
fi

for app in $LIST; do
  echo "Disabling: $app"
  pkgcmd -D --global -t app -n "$app" || true
done

pkill -f 'CloudServerAgent|csft-daemon|billing-helper|tvplus|samsung-analytics|ADPlayer|stt-client|mde-continuityagent' 2>/dev/null || true
sleep 5
free -m
