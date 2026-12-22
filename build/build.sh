#!/usr/bin/env bash
# FullMoon Kernel builder — GitHub Actions (ubuntu) or any Linux box.
#
#   PROFILE=stock|base|wifi|nethunter|full   (default: stock)
#   OC=1            also apply overclock/*.patch + 40-overclock.fragment
#   LLVM=1          full LLVM toolchain (default: Clang-compile + GNU-link, matching base source)
#   JOBS=<n>       parallelism (default: nproc)
#
# Every profile starts from gta7litewifi_defconfig and adds config/*.fragment files.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${PROFILE:-stock}"
OC="${OC:-0}"
JOBS="${JOBS:-$(nproc)}"
# gta7lite/android_kernel_samsung_ot8 @ lineage-21 : LOS-21 kernel for the T220,
# 4.19.325, WITH the full in-tree MTK connectivity driver (gen4m) at the correct
# CONSYS_6765 revision for this device's Wi-Fi firmware. All profiles build from it.
KERNEL_REPO="${KERNEL_REPO:-https://github.com/gta7lite/android_kernel_samsung_ot8}"
KERNEL_BRANCH="${KERNEL_BRANCH:-lineage-21}"
DEFCONFIG="${DEFCONFIG:-gta7litewifi_defconfig}"
case "$PROFILE" in
  stock|base|wifi|nethunter|full) ;;
  *) echo "!! unknown PROFILE=$PROFILE"; exit 1 ;;
esac

WS="$ROOT/kernel"; TC="$ROOT/toolchain"; OUT="$ROOT/out"; ART="$ROOT/artifacts"
mkdir -p "$TC" "$ART"
log(){ printf '\n\033[1;35m>> %s\033[0m\n' "$*"; }

# ---------------------------------------------------------------- source
if [ -d "$WS/.git" ] && [ "$(git -C "$WS" rev-parse --abbrev-ref HEAD)" != "$KERNEL_BRANCH" ]; then
  rm -rf "$WS"
fi
if [ ! -d "$WS/.git" ]; then
  log "cloning kernel source ($KERNEL_BRANCH)"
  git clone --depth 1 -b "$KERNEL_BRANCH" "$KERNEL_REPO" "$WS"
else
  log "kernel source present ($KERNEL_BRANCH), reusing"
fi

# empty .scmversion -> scripts/setlocalversion emits NO suffix (no git hash, no
# trailing '+' from our tree edits). uname -r must be exactly VERSION+LOCALVERSION.
: > "$WS/.scmversion"

# The LOS-21 ot8 tree has the full in-tree MTK connectivity driver already.
# We only need to defuse -Werror (drivers/misc/mediatek/Makefile:2
# 'subdir-ccflags-y := -Werror' -> whole mediatek/ tree; clang r416183b flags
# warnings the LOS GKI build tolerates).
if grep -qR -- '-Werror' "$WS/drivers/misc/mediatek/Makefile" 2>/dev/null; then
  find "$WS/drivers/misc/mediatek" \( -name 'Makefile' -o -name '*.mk' -o -name 'Kbuild' \) -print0 \
    | xargs -0 -r sed -i -E 's/(^|[[:space:]])-Werror(=[a-z0-9-]+)?\b/\1-Wno-error/g'
  log "-Werror neutralised in $(grep -rl -- '-Wno-error' "$WS/drivers/misc/mediatek" 2>/dev/null | wc -l) mediatek makefiles"
fi

# mt6765/plat_priv.c #includes <helio-dvfsrc-opp.h>; the MACH_MT6765 branch wants
# helio-dvfsrc-opp-mt6765.h which Samsung strips. Shim it (ddr_opp/vcore_opp come
# from mtk-pm-qos.h under MACH_MT6765; only vcore_dvfs_opp is still needed).
DVF="$WS/drivers/devfreq/helio-dvfsrc-opp-mt6765.h"
if [ ! -f "$DVF" ]; then
  log "shim: helio-dvfsrc-opp-mt6765.h"
  # mtk-pm-qos.h already defines enum ddr_opp / vcore_opp for MACH_MT6765 (8 levels).
  # The stale helio-dvfsrc-opp-mt6768.h redefines them (3 levels) -> clash. Only
  # thing the vendored gen4m plat file needs beyond pm-qos is enum vcore_dvfs_opp.
  cat > "$DVF" <<'EOF'
/* SPDX-License-Identifier: GPL-2.0 */
/* FullMoon shim: MT8768 == MACH_MT6765; ddr_opp/vcore_opp come from mtk-pm-qos.h */
#ifndef __HELIO_DVFSRC_OPP_MT6765_H
#define __HELIO_DVFSRC_OPP_MT6765_H
#include <linux/soc/mediatek/mtk-pm-qos.h>

#ifndef VCORE_DVFS_OPP_NUM
enum vcore_dvfs_opp {
	VCORE_DVFS_OPP_0 = 0,  VCORE_DVFS_OPP_1,  VCORE_DVFS_OPP_2,  VCORE_DVFS_OPP_3,
	VCORE_DVFS_OPP_4,      VCORE_DVFS_OPP_5,  VCORE_DVFS_OPP_6,  VCORE_DVFS_OPP_7,
	VCORE_DVFS_OPP_8,      VCORE_DVFS_OPP_9,  VCORE_DVFS_OPP_10, VCORE_DVFS_OPP_11,
	VCORE_DVFS_OPP_12,     VCORE_DVFS_OPP_13, VCORE_DVFS_OPP_14, VCORE_DVFS_OPP_15,
	VCORE_DVFS_OPP_NUM,
	VCORE_DVFS_OPP_UNREQ = MTK_PM_QOS_VCORE_DVFS_FORCE_OPP_DEFAULT_VALUE,
};
#endif

#ifndef DDR_OPP_NUM
#define DDR_OPP_NUM   8   /* MT6765 ddr_opp: DDR_OPP_0..7 */
#endif
#ifndef VCORE_OPP_NUM
#define VCORE_OPP_NUM 8   /* MT6765 vcore_opp: VCORE_OPP_0..7 */
#endif
#endif /* __HELIO_DVFSRC_OPP_MT6765_H */
EOF
fi

# ---------------------------------------------------------------- rtl8812au
# RTL8812AU/8821AU/8814AU: never in mainline 4.19, so vendor aircrack-ng's driver
# (monitor mode + injection) next to the in-tree Realtek ones. Pinned by commit.
RTW_REPO=https://github.com/aircrack-ng/rtl8812au
RTW_COMMIT=734485506a30d6237c2deaad666a19f8ca5379f2
case "$PROFILE" in wifi|nethunter|full)
  RTK="$WS/drivers/net/wireless/realtek"
  if [ ! -f "$RTK/rtl8812au/.fullmoon-$RTW_COMMIT" ]; then
    log "vendor rtl8812au @ ${RTW_COMMIT:0:12}"
    rm -rf "$RTK/rtl8812au"
    git init -q "$RTK/rtl8812au"
    git -C "$RTK/rtl8812au" fetch -q --depth 1 "$RTW_REPO" "$RTW_COMMIT"
    git -C "$RTK/rtl8812au" checkout -q FETCH_HEAD
    rm -rf "$RTK/rtl8812au/.git"
    # arm64 platform block instead of the desktop default
    sed -i -e 's/^CONFIG_PLATFORM_I386_PC = y/CONFIG_PLATFORM_I386_PC = n/' \
           -e 's/^CONFIG_PLATFORM_ARM64_RPI = n/CONFIG_PLATFORM_ARM64_RPI = y/' "$RTK/rtl8812au/Makefile"
    # GCC-only warning switches: the kernel makes Clang reject unknown ones
    sed -i -e '/-Wno-cast-function-type/d' -e '/-Wno-stringop-overread/d' "$RTK/rtl8812au/Makefile"
    # redeclared as int, but console.h says bool: a hard error with Clang. Unused here.
    sed -i '/^extern int console_suspend_enabled;/d' "$RTK/rtl8812au/os_dep/linux/usb_intf.c"
    touch "$RTK/rtl8812au/.fullmoon-$RTW_COMMIT"
  fi
  grep -q rtl8812au "$RTK/Makefile" || echo 'obj-$(CONFIG_88XXAU) += rtl8812au/' >> "$RTK/Makefile"
  grep -q rtl8812au "$RTK/Kconfig" || \
    sed -i '/rtl8xxxu\/Kconfig"/a source "drivers/net/wireless/realtek/rtl8812au/Kconfig"' "$RTK/Kconfig"
  grep -q rtl8812au "$RTK/Kconfig" || { echo "!! rtl8812au Kconfig hook failed"; exit 1; }
  ;;
esac

# ---------------------------------------------------------------- toolchain
# LOS-21 ot8 builds with Clang r416183b + LLVM=1 (per build.config.common).
if [ ! -x "$TC/clang/bin/clang" ]; then
  log "fetch Clang r416183b (LineageOS prebuilt)"
  git clone --depth 1 https://github.com/LineageOS/android_prebuilts_clang_kernel_linux-x86_clang-r416183b "$TC/clang"
fi
export PATH="$TC/clang/bin:$PATH"
export ARCH=arm64 SUBARCH=arm64 KBUILD_BUILD_USER=fullmoon KBUILD_BUILD_HOST=ci
"$TC/clang/bin/clang" --version | head -1 || true

# MediaTek's DrvGen.py (dts codegen, tools/dct/) is python2-only: bare `print`
# statements and `except Exception, e:`. drvgen.mk invokes it as `$(python)`, so
# pin that to a real python2 (installed from apt on the ubuntu-22.04 runner).
PY2="$(command -v python2 || command -v python2.7 || true)"
if [ -z "$PY2" ]; then
  log "python2 absent -> 2to3-porting tools/dct/ in place"
  2to3 -w -n --no-diffs "$WS/tools/dct" >/dev/null 2>&1 || true
  PY2="$(command -v python3)"
fi
log "drvgen python: $PY2"

MAKE=( make -C "$WS" O="$OUT" -j"$JOBS" ARCH=arm64
       LLVM=1 LLVM_IAS=1
       CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy
       OBJDUMP=llvm-objdump STRIP=llvm-strip READELF=llvm-readelf
       CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu-
       "python=$PY2" "PYTHON=$PY2" )

# ---------------------------------------------------------------- FullMoon banner
if [ -f "$ROOT/banner/version_append.c" ] && ! grep -q "FullMoon Kernel banner" "$WS/init/version.c"; then
  log "injecting FullMoon banner into init/version.c (profile=$PROFILE)"
  printf '#define FULLMOON_PROFILE "%s"\n' "$PROFILE" > "$WS/init/fullmoon_profile.h"
  { echo; echo '#include "fullmoon_profile.h"'; cat "$ROOT/banner/version_append.c"; } >> "$WS/init/version.c"
fi

# ---------------------------------------------------------------- patches
shopt -s nullglob
PATCHSETS=( "$ROOT"/patches/*.patch )                 # common: every profile
[ "$OC" = "1" ] && PATCHSETS+=( "$ROOT"/overclock/*.patch )
for p in "${PATCHSETS[@]}"; do
  log "patch: $(basename "$p")"
  if git -C "$WS" apply --check --whitespace=nowarn "$p" 2>/dev/null; then
    git -C "$WS" apply --whitespace=nowarn "$p"
  else
    patch -d "$WS" -p1 --fuzz=3 --no-backup-if-mismatch --forward < "$p" \
      || { echo "!! patch failed: $p"; exit 1; }
  fi
done

# ---------------------------------------------------------------- config
log "base defconfig: $DEFCONFIG  (branch $KERNEL_BRANCH)"
rm -rf "$OUT"; mkdir -p "$OUT"
"${MAKE[@]}" "$DEFCONFIG"

# 00-vermagic (uname -r pin) on EVERY profile incl. stock. The LOS gta7litewifi
# defconfig already builds the internal Wi-Fi (gen4m, CONSYS_6765) correctly.
FRAGS=( 00-vermagic.fragment )
case "$PROFILE" in
  stock)           ;;
  base)            FRAGS+=( 05-bringup.fragment 10-base.fragment 15-extras.fragment ) ;;
  wifi)            FRAGS+=( 05-bringup.fragment 10-base.fragment 15-extras.fragment 20-usb-wifi.fragment ) ;;
  nethunter|full)  FRAGS+=( 05-bringup.fragment 10-base.fragment 15-extras.fragment \
                            20-usb-wifi.fragment 25-pentest.fragment 30-nethunter.fragment ) ;;
esac
[ "$OC" = "1" ] && FRAGS+=( 40-overclock.fragment )

if [ ${#FRAGS[@]} -gt 0 ]; then
  log "merge fragments: ${FRAGS[*]}"
  paths=(); for f in "${FRAGS[@]}"; do paths+=( "$ROOT/config/$f" ); done
  ( cd "$WS" && ARCH=arm64 ./scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" "${paths[@]}" )
  "${MAKE[@]}" olddefconfig
  log "requested symbols missing from final .config:"
  grep -hoE '^# ?CONFIG_[A-Z0-9_]+|^CONFIG_[A-Z0-9_]+' "${paths[@]}" \
    | sed 's/^# //; s/ is not set//; s/=.*//' | sort -u \
    | while read -r s; do grep -qE "^($s=| ?# $s is not set)" "$OUT/.config" || echo "   MISSING  $s"; done || true
fi

# ---------------------------------------------------------------- build
log "compile ($PROFILE oc=$OC llvm=${LLVM:-0} -j$JOBS)"
# The vendored driver is the likeliest thing to break: build it first, fail in minutes.
if [ -d "$WS/drivers/net/wireless/realtek/rtl8812au" ] && grep -q '^CONFIG_88XXAU=' "$OUT/.config"; then
  log "compile rtl8812au first"
  "${MAKE[@]}" -k drivers/net/wireless/realtek/rtl8812au/ 2>&1 | tee "$ROOT/driver.log" || {
    log "rtl8812au failed:"; grep -E 'error:' "$ROOT/driver.log" | sort | uniq -c | sort -rn | head -60 || true
    cp "$ROOT/driver.log" "$ART/build.log"; exit 1; }
fi

# -k: keep going after an error so ONE run surfaces every error, not just the first.
BUILD_RC=0
"${MAKE[@]}" -k 2>&1 | tee "$ROOT/build.log" || BUILD_RC=$?

if [ "$BUILD_RC" != 0 ]; then
  log "build had errors (rc=$BUILD_RC) — every 'error:' below, fix them all at once:"
  grep -nE ": error:|fatal error:|Error 1$" "$ROOT/build.log" | grep -viE "Broken pipe|LLVM ERROR: IO" | sort -u -t: -k1 | head -60 || true
fi

# ---------------------------------------------------------------- collect
log "collect"
B="$OUT/arch/arm64/boot"
cp -v "$ROOT/build.log" "$ART/" 2>/dev/null || true
[ -f "$OUT/.config" ] && cp -v "$OUT/.config" "$ART/config-$PROFILE.txt"
for f in Image Image.gz Image.gz-dtb dtbo.img; do [ -f "$B/$f" ] && cp -v "$B/$f" "$ART/"; done
find "$B" -maxdepth 2 -name '*.dtb' -exec sh -c 'cat "$@" > "'"$ART"'/dtb.combined"' _ {} + 2>/dev/null || true

# =m drivers (external USB Wi-Fi adapters etc, wifi/nethunter/full profiles)
# compile fine -- build.log shows "Building modules, stage 2" + MODPOST -- but
# were never collected anywhere, so nothing ever reached the device: confirmed
# on-device `lsmod` empty even after a matching USB chip enumerated correctly
# over a working USB-host path. modules_install + depmod so modules.dep/
# modules.alias exist for on-device modprobe, tarred as one artifact.
if find "$OUT" -name '*.ko' -print -quit | grep -q .; then
  log "collect modules"
  MODSTAGE="$ROOT/modstage"; rm -rf "$MODSTAGE"; mkdir -p "$MODSTAGE"
  "${MAKE[@]}" modules_install INSTALL_MOD_PATH="$MODSTAGE" INSTALL_MOD_STRIP=1 2>&1 | tail -20
  KREL="$(cat "$OUT/include/config/kernel.release" 2>/dev/null || true)"
  [ -n "$KREL" ] && depmod -b "$MODSTAGE" "$KREL" 2>&1 | tail -10
  ( cd "$MODSTAGE" && tar czf "$ART/modules-$PROFILE.tar.gz" lib )
fi

{ echo "profile=$PROFILE oc=$OC llvm=${LLVM:-0} branch=$KERNEL_BRANCH defconfig=$DEFCONFIG rc=$BUILD_RC"
  echo "kernel-src: $(git -C "$WS" rev-parse --short HEAD)"
  echo "built:      $(date -u +%FT%TZ)"
  "$TC/clang/bin/clang" --version | head -1
} > "$ART/BUILD-INFO.txt"
ls -la "$ART"
log "done (build rc=$BUILD_RC)"
exit "$BUILD_RC"
