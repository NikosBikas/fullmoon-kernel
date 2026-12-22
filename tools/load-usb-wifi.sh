#!/usr/bin/env bash
# Load a FullMoon USB Wi-Fi module on-demand (after install-modules.sh has put
# them on-device). Uses busybox modprobe so dependency chains resolve from the
# depmod-generated modules.dep -- e.g. `rtl8192cu` alone pulls in rtlwifi +
# rtl8192c-common automatically, no manual insmod ordering.
#
#   ./tools/load-usb-wifi.sh rtl8192cu   [adb-serial]
#   ./tools/load-usb-wifi.sh mt76x0      [adb-serial]
#   ./tools/load-usb-wifi.sh rt2800usb   [adb-serial]
#   ./tools/load-usb-wifi.sh --auto      [adb-serial]   # match by lsusb id table, best-effort
set -euo pipefail
MOD="${1:?module name, e.g. rtl8192cu / mt76x0 / rt2800usb / zd1211rw / p54usb  (or --auto)}"
SERIAL="${2:-}"
ADB=(adb); [ -n "$SERIAL" ] && ADB=(adb -s "$SERIAL")
MDIR=/data/adb/fullmoon/modules/lib/modules
BB=/data/adb/magisk/busybox

"${ADB[@]}" shell 'su -c true' || { echo "need root adb"; exit 1; }

if [ "$MOD" = "--auto" ]; then
  echo "== plugged USB devices =="
  "${ADB[@]}" shell "su -c 'lsusb'"
  echo "== loading every FullMoon Wi-Fi module (kernel resolves which one actually binds) =="
  for m in 88XXau rt2800usb mt76x0 mt76x2u rtl8192cu rtl8xxxu r8712u zd1211rw p54usb; do
    "${ADB[@]}" shell "su -c '$BB modprobe -d $MDIR $m'" 2>&1 | sed "s/^/[$m] /"
  done
else
  "${ADB[@]}" shell "su -c '$BB modprobe -d $MDIR $MOD'"
fi

echo "== net interfaces now =="
"${ADB[@]}" shell "su -c 'ip link show'"
echo "== loaded modules =="
"${ADB[@]}" shell "su -c 'lsmod'"
