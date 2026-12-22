<a href="https://nikosbikas.github.io/fullmoon-kernel/"><img src="docs/banner.webp" width="100%" alt="FullMoon Kernel: Linux 4.19 for the Galaxy Tab A7 Lite (SM-T220), beside a full moon drawn from hex digits"></a>

# FullMoon Kernel

**A custom Linux 4.19.325 kernel for the Wi-Fi-only Samsung Galaxy Tab A7 Lite (SM-T220, `gta7litewifi`).**
It adds in-kernel WireGuard, USB Wi-Fi drivers and the options Kali NetHunter needs. Magisk stays installed.

[**Download**](https://github.com/NikosBikas/fullmoon-kernel/releases) · [Project page](https://nikosbikas.github.io/fullmoon-kernel/) · [What works](#what-works) · [Profiles](#build-profiles) · [Build](#build) · [Flash](#flash) · [Tools](#tools)

> [!WARNING]
> This replaces the boot partition. A bad kernel can leave the tablet unable to boot, and
> recovery then needs a Windows PC, Odin and Samsung's stock T220 firmware. Have all three
> ready before every new build. Only for the SM-T220.

## What works

| Feature | State | Notes |
|---|---|---|
| Boot, SELinux enforcing, Magisk root | **Tested** | `nethunter` profile on Android 14 |
| Built-in Wi-Fi | **Tested** | Compiled from source |
| WireGuard | **Tested** | In the kernel |
| USB host mode | **Tested** | Realtek RTL8152 Ethernet came up as `eth0` through an OTG hub |
| Cameras, speaker, Bluetooth on, sleep and wake | **Tested** | Short checks on beta 2 |
| Crash logs across a reboot | **Tested** | `/sys/fs/pstore` |
| CPU governor switching | **Tested** | `tools/tweaks.sh` |
| USB Wi-Fi adapters | Compiled in | [Supported chipsets](https://nikosbikas.github.io/fullmoon-kernel/#adapters) |
| Monitor mode and packet injection | Unconfirmed | Depends on the adapter |
| SDR, CAN, external Bluetooth, HID gadget | Compiled in | Not tested on hardware |
| RTL8812AU, RTL8821AU, RTL8814AU | Driver loads | Since beta 2. Not tested with an adapter |
| Overclocking | Not available | The frequency tables aren't written |

**Have a USB Wi-Fi adapter?** None have been tested yet. [Send a test report](https://github.com/NikosBikas/fullmoon-kernel/issues/new?template=adapter-report.yml) and it can be marked as confirmed.

> [!NOTE]
> Android sets TCP congestion control back to `cubic` at boot. BBR is built in, and you can
> select it as root with `sysctl -w net.ipv4.tcp_congestion_control=bbr`.

## Build profiles

Each profile includes the ones above it. Start with `stock`.

| Profile | Adds |
|---|---|
| `stock` | The LineageOS device config with FullMoon's boot banner |
| `base` | WireGuard, network and memory options, crash logging |
| `wifi` | USB Wi-Fi adapters and USB serial converters |
| `nethunter` | USB gadgets, SDR, CAN, Bluetooth, network filesystems, tracing |
| `full` | Reserved for overclocking; the same as `nethunter` today |

## Build

In GitHub Actions, run the `build` workflow and choose a profile. It takes about 20
minutes. On an Ubuntu 22.04 machine:

```bash
PROFILE=nethunter ./build/build.sh
```

The results land in `artifacts/`: `Image.gz`, the final config, the build log and, when
the profile has modules, `modules-<profile>.tar.gz`.

## Flash

You need an unlocked bootloader, Magisk root and ADB. Put `Image.gz` and the modules file from the
[releases page](https://github.com/NikosBikas/fullmoon-kernel/releases), or from your own build, in `artifacts/`.

Beta 2 runs on a real SM-T220. It hasn't had long-term use yet.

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

| Script | What it does |
|---|---|
| `flash-on-device.sh` | Swaps the kernel over ADB and keeps Magisk |
| `install-modules.sh` | Installs the driver modules on the tablet |
| `load-usb-wifi.sh` | Loads the module for your adapter |
| `mkboottar.sh` | Packages a boot image for Odin |
| `tweaks.sh` | Full CPU speed while the screen is on; also turns off UI animations |
| `fullmoon-fetch` | neofetch with a moon |

## License and use

GPL-2.0, like the Linux kernel. Built from the gta7lite project's
[LineageOS 21 kernel](https://github.com/gta7lite/android_kernel_samsung_ot8/tree/lineage-21),
with thanks to its developers. Moon data: NASA's Scientific Visualization Studio.

Use the security features only on hardware and networks you own or have permission to
test. This project isn't affiliated with Samsung and comes with no warranty.
