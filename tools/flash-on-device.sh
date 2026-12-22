#!/usr/bin/env bash
# Swap ONLY the kernel in the tablet's current (Magisk-patched) boot image, over ADB.
# Keeps Magisk + all /data/adb modules & service.d scripts. No PC needed for the swap
# itself — but a bad kernel still means Odin recovery, so do the FIRST run with a PC ready.
#
#   ./tools/flash-on-device.sh  artifacts/Image.gz-dtb  [adb-serial]
set -euo pipefail
KIMG="${1:?path to new kernel Image (Image.gz (this device) / Image.gz-dtb)}"
SERIAL="${2:-}"
ADB=(adb); [ -n "$SERIAL" ] && ADB=(adb -s "$SERIAL")

"${ADB[@]}" shell 'su -c true' || { echo "need root adb"; exit 1; }
echo "== backing up current boot to /sdcard/boot-backup-$(date +%s).img =="
TS=$(date +%s)
"${ADB[@]}" shell "su -c 'dd if=/dev/block/by-name/boot of=/sdcard/boot-backup-$TS.img'"
"${ADB[@]}" pull "/sdcard/boot-backup-$TS.img" "./boot-backup-$TS.img"

echo "== unpack current boot, swap kernel, repack =="
"${ADB[@]}" push "$KIMG" /data/local/tmp/newkernel
"${ADB[@]}" shell 'su -c "
  set -e
  cd /data/local/tmp
  MB=/data/adb/magisk/magiskboot
  dd if=/dev/block/by-name/boot of=cur-boot.img
  \$MB unpack cur-boot.img
  cp newkernel kernel
  \$MB repack cur-boot.img new-boot.img
  \$MB cleanup || true
  echo new-boot size: \$(stat -c %s new-boot.img)
"'
echo
read -r -p "Write new-boot.img to the boot partition now? [type YES] " ok
[ "$ok" = "YES" ] || { echo "aborted; nothing written"; exit 1; }
"${ADB[@]}" shell 'su -c "dd if=/data/local/tmp/new-boot.img of=/dev/block/by-name/boot && sync && echo flashed"'
"${ADB[@]}" shell 'su -c "rm -f /data/local/tmp/newkernel /data/local/tmp/cur-boot.img /data/local/tmp/new-boot.img"'
echo "== reboot to test:  ${ADB[*]} reboot =="
echo "== restore if it hangs:  ${ADB[*]} shell su -c 'dd if=/sdcard/boot-backup-$TS.img of=/dev/block/by-name/boot' =="
echo "   (or Odin the stock AP if you can't get adb back)"
