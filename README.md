# SFOS 1.1

**English** · [Tiếng Việt](README.vi.md) · [SF Kernel](https://github.com/assnssters/sf-kernel) · [SF Desktop](https://github.com/assnssters/sf-desktop)

SFOS provides an amd64 root filesystem based on [Ubuntu Base 24.04.4 LTS](https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/). This repository builds `build/sfos.ext4`. SF Kernel adds the boot loader and kernel, and can package the filesystem into a writable raw disk for USB or IDE. KDE Plasma and the Windows runtime are selected at kernel build time.

## Build and boot

Place `sfos` and `sf-kernel` in the same parent directory. Install the [kernel build tools](https://github.com/assnssters/sf-kernel#build-and-boot) on the host. From `sfos`, run the following commands as a regular user.

```sh
sudo apt-get install make bash curl ca-certificates coreutils findutils tar gzip fakeroot e2fsprogs
make
make -C ../sf-kernel -j4 sfos DESKTOP=none WINDOWS=off
```

At `sfos#`, use `exit` on tty1 to flush the filesystem and shut down. The first launch copies the seed into `state/sfos/rootfs.ext4` in the kernel checkout. Later launches reuse that copy, including your packages and files. Set `SFOS_DIR` to a different directory for a new machine. `/tmp` lives in RAM.

To use the [published filesystem](https://github.com/assnssters/sfos/releases/tag/v1.1.0), download `sfos-v1.1.0-amd64.ext4.gz`, verify it against `SHA256SUMS` and set `SFOS_FS` to its absolute path on the kernel build command. The compressed file can be used directly.

## Raw disk and desktop options

Run these commands from `sfos` to build a native desktop disk, boot it as USB, then restart it as IDE after shutdown.

```sh
make -C ../sf-kernel -j4 raw DESKTOP=native WINDOWS=win64
make -C ../sf-kernel raw-usb DESKTOP=native SF_GUI=1
make -C ../sf-kernel raw-run DESKTOP=native SF_GUI=1
```

The disk is `../sf-kernel/state/raw/sfos-native.img`. Choose a new `RAW_IMAGE` path for a second build. The image includes three partitions. SFOS occupies the writable third partition. The [boot path](https://github.com/assnssters/sf-kernel#raw-disk-and-usb) uses legacy x86-64 BIOS EDD and has been verified with QEMU USB storage and IDE.

For KDE Plasma 6.6.7, install the [Plasma dependencies](https://github.com/assnssters/sf-desktop/blob/main/docs/plasma.md) on Ubuntu 26.04 and select `DESKTOP=plasma` on all three commands. At `sfos#`, type `xstart`. Open Terminal from the panel and press **Alt+Esc** to return to the console. The Plasma builder expands a fresh copy of the seed by 768 MiB.

`WINDOWS=off` omits the Windows DLLs. `win64` includes the x64 runtime with selected Wine implementations. `wow64` adds i386 console support. Supply your own applications through `WIN_APPS` at build time and run them from `/Windows/Apps/`. Plasma displays supported x64 Win32 controls through Qt and KDE.

## Packages and storage

```sh
apt update
apt install -y file
file /bin/bash
dpkg --audit
exit
```

The [APT sources](overlay/etc/apt/sources.list.d/ubuntu.sources) enable `main` for `noble`, `noble-updates` and `noble-security`. APT uses Ubuntu archive signatures and package hashes. The [single-user configuration](overlay/etc/apt/apt.conf.d/99sfos) uses IPv4, runs downloads as root and disables progress PTYs, translations and automatic installation of recommended packages. The guest uses DHCP. Packages requiring a full systemd session and distribution upgrades are outside the verified configuration.

The [build script](filesystem.sh) checks the Ubuntu Base SHA-256, preserves owners, applies the [overlay](overlay/), creates the filesystem with `mke2fs -d` and runs `e2fsck -fn`. It uses `fakeroot` for non-root builds and requires no mount. The default sparse ext4 filesystem is 1 GiB with 4 KiB blocks and label `sfos-root`.

Use `make SIZE=2G` for a larger initial filesystem or `make BASE=/path/to/ubuntu-base-24.04.4-base-amd64.tar.gz` for an existing archive. `make clean` removes the SFOS `build/` directory, including the generated seed. Package versions are recorded in `/var/lib/dpkg/status` and license notices in `/usr/share/doc/*/copyright`.
