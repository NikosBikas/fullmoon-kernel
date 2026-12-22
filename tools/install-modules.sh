#!/usr/bin/env bash
# Push + install a FullMoon modules-<profile>.tar.gz onto the tablet (persists
# under /data/adb, survives reboot). Load one on-demand with load-usb-wifi.sh.
#
#   ./tools/install-modules.sh artifacts/modules-wifi.tar.gz [adb-serial]
set -euo pipefail
TARBALL="${1:?path to modules-<profile>.tar.gz}"
SERIAL="${2:-}"
ADB=(adb); [ -n "$SERIAL" ] && ADB=(adb -s "$SERIAL")

"${ADB[@]}" shell 'su -c true' || { echo "need root adb"; exit 1; }
DEV_KREL="$("${ADB[@]}" shell uname -r | tr -d '\r')"
echo "== device kernel: $DEV_KREL =="

"${ADB[@]}" push "$TARBALL" /data/local/tmp/modules.tar.gz
"${ADB[@]}" shell "su -c '
  set -e
  rm -rf /data/adb/fullmoon/modules
  mkdir -p /data/adb/fullmoon/modules
  cd /data/adb/fullmoon/modules
  tar xzf /data/local/tmp/modules.tar.gz
  rm -f /data/local/tmp/modules.tar.gz
  echo installed:; ls lib/modules/
'"
echo "== done. Load one with: ./tools/load-usb-wifi.sh <module-name> [serial] =="
