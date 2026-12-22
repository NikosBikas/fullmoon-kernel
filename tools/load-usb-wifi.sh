#!/usr/bin/env bash
# Load a FullMoon USB Wi-Fi module on demand (after install-modules.sh has put
# them on the tablet). Other modules it needs are loaded first, in the order
# modules.dep gives -- `rtl8192cu` alone pulls in rtlwifi and the rest.
#
#   ./tools/load-usb-wifi.sh 88XXau      [adb-serial]
#   ./tools/load-usb-wifi.sh rt2800usb   [adb-serial]
#   ./tools/load-usb-wifi.sh --auto      [adb-serial]   # load every adapter driver
#
# Nothing loads by itself after a reboot. Run this again when you need it.
set -euo pipefail
MOD="${1:?module name, e.g. 88XXau / rt2800usb / rtl8192cu / mt76x0  (or --auto)}"
SERIAL="${2:-}"
ADB=(adb); [ -n "$SERIAL" ] && ADB=(adb -s "$SERIAL")

"${ADB[@]}" shell 'su -c true' </dev/null || { echo "need root adb"; exit 1; }

MODS=("$MOD")
if [ "$MOD" = "--auto" ]; then
  echo "== plugged USB devices =="
  "${ADB[@]}" shell "su -c lsusb" </dev/null
  MODS=(88XXau rt2800usb mt76x0 mt76x2u rtl8192cu rtl8xxxu r8712u zd1211rw p54usb)
fi

# Runs on the tablet. Magisk's modprobe can't read a module folder of our own.
"${ADB[@]}" shell "su -c 'sh -s ${MODS[*]}'" <<'REMOTE'
cd "/data/adb/fullmoon/modules/lib/modules/$(uname -r)" || {
  echo "no modules for this kernel. Run tools/install-modules.sh first"; exit 1; }
failed=0
for want in "$@"; do
  line=$(grep -E "(^|/)$want\.ko:" modules.dep)
  if [ -z "$line" ]; then echo "$want: not in this build"; failed=1; continue; fi
  order=${line%%:*}
  for dep in ${line#*:}; do order="$dep $order"; done
  result=loaded
  for ko in $order; do
    name=$(basename "$ko" .ko | tr - _)
    [ -d "/sys/module/$name" ] && continue
    insmod "$ko" || { result="failed at $name"; failed=1; break; }
  done
  echo "$want: $result"
done
echo "== network interfaces =="
ip -br link | grep -E '^(wl|wlan|eth)'
exit $failed
REMOTE
