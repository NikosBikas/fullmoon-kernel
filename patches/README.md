# Patches

Every `*.patch` here is applied in filename order, before configuration, on every profile.

- `10-xhci-handshake-prototype.patch` fixes a header that no longer matches its function,
  which stops the build as soon as USB host support is enabled.

The `rtl8812au` driver isn't a patch: `build/build.sh` fetches aircrack-ng's source at a fixed commit.

The MediaTek Wi-Fi, Bluetooth and GPS drivers are built from source, so Samsung's
prebuilt vendor modules aren't needed.
