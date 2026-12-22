# FullMoon Kernel for the Galaxy Tab A7 Lite (SM-T220)

A custom Linux 4.19.325 kernel for the Wi-Fi-only Samsung Galaxy Tab A7 Lite
(`gta7litewifi`, MediaTek MT8768). It adds in-kernel WireGuard, USB Wi-Fi drivers
and the options Kali NetHunter needs. Magisk stays installed.

It is built from the gta7lite project's
[LineageOS 21 kernel](https://github.com/gta7lite/android_kernel_samsung_ot8/tree/lineage-21)
and runs on Samsung's Android 14 firmware.

> **Warning:** this replaces the boot partition. A bad kernel can leave the tablet
> unable to boot, and recovery then needs a Windows PC, Odin and Samsung's stock T220
> firmware. Have all three ready before every new build. Only for the SM-T220.

## Status

Checked on a real SM-T220 with the `nethunter` profile:

- Boots, with SELinux enforcing and Magisk root
- Built-in Wi-Fi, compiled from source
- WireGuard in the kernel
- USB host mode through an OTG hub (a Realtek RTL8152 Ethernet adapter came up as `eth0`)
- Crash logs kept across a reboot (`/sys/fs/pstore`)
- `tools/tweaks.sh` CPU governor switching

Compiled in, but not confirmed on hardware: every USB Wi-Fi driver, monitor mode and
packet injection, SDR, CAN, external Bluetooth and the standalone HID gadget.

Not available yet: RTL8812AU/21AU/14AU (the driver isn't in this source tree) and
overclocking (the frequency tables aren't written).

Android sets TCP congestion control back to `cubic` at boot. BBR is built in, and you
can select it with `sysctl -w net.ipv4.tcp_congestion_control=bbr` as root.

## Build profiles

| Profile | Adds |
|---|---|
| `stock` | The LineageOS device config with FullMoon's boot banner |
| `base` | WireGuard, network and memory options, crash logging |
| `wifi` | USB Wi-Fi adapters and USB serial converters |
| `nethunter` | USB gadgets, SDR, CAN, Bluetooth, network filesystems, tracing |
| `full` | Reserved for overclocking; the same as `nethunter` today |

Each profile includes the ones above it. Start with `stock`.

## Build

In GitHub Actions, run the `build` workflow and choose a profile. It takes about 20
minutes. On an Ubuntu 22.04 machine:

```bash
PROFILE=nethunter ./build/build.sh
```

The results land in `artifacts/`: `Image.gz`, the final config, the build log and, when
the profile has modules, `modules-<profile>.tar.gz`.

## Flash

You need an unlocked bootloader, Magisk root and ADB.

```bash
./tools/flash-on-device.sh artifacts/Image.gz
adb reboot
adb shell su -c 'cat /proc/fullmoon'
```

The script backs up the current boot image, swaps only the kernel inside it, and writes
nothing until you type `YES`. It prints the restore command at the end.

For USB adapters, install the modules and load the one you need:

```bash
./tools/install-modules.sh artifacts/modules-nethunter.tar.gz
./tools/load-usb-wifi.sh rt2800usb
```

## Tools

- `flash-on-device.sh`: swap the kernel over ADB, keeping Magisk
- `install-modules.sh`, `load-usb-wifi.sh`: install and load driver modules
- `mkboottar.sh`: package a boot image for Odin
- `tweaks.sh`: full CPU speed while the screen is on; it also turns off UI animations
- `fullmoon-fetch`: neofetch with a moon

## License and use

GPL-2.0, like the Linux kernel. Thanks to the gta7lite and LineageOS developers.

Use the security features only on hardware and networks you own or have permission to
test. This project isn't affiliated with Samsung and comes with no warranty.
