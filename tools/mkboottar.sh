#!/usr/bin/env bash
# Repack a freshly built kernel Image into an Odin-flashable boot.tar.
# Needs: a STOCK boot.img (from your AP firmware) + magiskboot.
#
#   ./tools/mkboottar.sh  stock/boot.img  artifacts/Image.gz-dtb  out-boot
#
# Produces out-boot/boot.img and out-boot/boot.tar  (flash boot.tar in Odin -> AP).
set -euo pipefail
STOCK="${1:?stock boot.img}"; KIMG="${2:?new kernel Image}"; OUTD="${3:-out-boot}"
MAGISKBOOT="${MAGISKBOOT:-magiskboot}"
command -v "$MAGISKBOOT" >/dev/null || { echo "magiskboot not found (grab it from a Magisk apk, or pull /data/adb/magisk/magiskboot off the tablet)"; exit 1; }
mkdir -p "$OUTD"; cd "$OUTD"
cp "../$STOCK" boot.img 2>/dev/null || cp "$STOCK" boot.img
"$MAGISKBOOT" unpack boot.img
cp "$OLDPWD/$KIMG" kernel
"$MAGISKBOOT" repack boot.img boot-new.img
mv -f boot-new.img boot.img
"$MAGISKBOOT" cleanup || true
tar -H ustar -c -f boot.tar boot.img
echo "==> $OUTD/boot.img  and  $OUTD/boot.tar"
echo "    Odin: BL/CP/CSC empty, AP = boot.tar   (or: adb push boot.img + dd to /dev/block/by-name/boot)"
