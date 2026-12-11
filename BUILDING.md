# Building lisa (Xiaomi 11 Lite 5G NE) for HakiOS

This repository describes one phone for the HakiOS kernel: `board.dts` (what the phone has and where), `soc.dtsi`
(where its chip's blocks are), and `README.md` (what works on it, and how that was seen). The kernel, the loader and
every driver are in the kernel's repository; nothing of them is copied here. Every file and directory of a
repository like this one, who writes it and whether it is committed: the kernel's Documentation/porting.md, "Or keep
it in a repository of your own".

In a checkout of the kernel's repository:

```sh
make phone FROM=URL-OF-THIS-REPOSITORY DEVICE=lisa   # this package brought in, the kernel and the loader built, one image
make image DEVICE=lisa DEFCONFIG=lisa_defconfig       # again, for another kind of run
make publish DEVICE=lisa REPO=PATH-OF-A-CHECKOUT-OF-THIS-REPOSITORY   # the image into images/ here
```

`FROM=` also takes the directory of a checkout of this repository, for work that is not pushed yet. The image is
`build/images/lisa/` of the kernel's checkout; it has a `boot.img` for `fastboot boot` when the phone's UEFI build is in
`firmware/lisa/uefi/` there and `board.dts` has a `uefi { }` section (Documentation/porting.md, step 2).

To run it from the phone's RAM (nothing is written to its storage) with the kernel's `./bench`:

```sh
BENCH_BOARD=lisa make ready                     # what the runs need, all here? before the phone is connected
BENCH_BOARD=lisa make day                       # the runs in order; their logs and a summary in logs/day-TIME/
```

`tools/device.py add --from URL#v1` takes this repository at a tag or a commit, `tools/device.py update lisa` takes
it again as it is now; `tools/boards.py check` says what is not right in it yet and `tools/boards.py status lisa` what
the phone can turn on next. The kernel's Documentation/porting.md goes through a port step by step, and
Documentation/images.md through images.

## What is not here, and never is

- Apple's files: no IPSW, no system image, no identity made from one. An image published in `images/` carries none;
  whoever boots it gives it their own (`tools/image.py personalize`).
- The phone's device tree as Android has it, and its firmware files: they are the vendor's.
- The UEFI build (`firmware/lisa/uefi/` in the kernel's checkout) unless you may publish its vendor's drivers: then
  `tools/image.py publish --with-uefi` puts `boot.img` beside the payload.

`.gitignore` keeps the usual ones out, and `tools/device.py add` leaves the same files where they are when it brings
the package in from a directory; the check in `.github/workflows/` holds every push to the kernel's checks of a
package.

## Lisa-Specific Build Notes

### Boot Image Requirements
- **Header version 3** (ABL rejects v1/v2)
- **Uncompressed kernel** (ABL rejects gzipped kernels with "Load Error")
- Use `prebuilt/mkbootimg.py --header_version 3 --kernel <uncompressed>`

### UEFI (LisaPkg)
- Based on Mu-Silicium with Xiaomi's lisaPkg DXEs (OS2.0.6.0.UKOEUXM)
- Key DXEs: UsbDeviceDxe, UsbfnDwc3Dxe, UFSDxe, ChargerExDxe
- **ChargerExDxe fails** with `battery=1` (EFI_DEVICE_ERROR 0x8000000000000007)
- Keep `battery=0` in early boot phases; move battery to ADSP path in kernel

### UEFI Build Process
```bash
# 1. Set up LisaPkg in Mu-Silicium (from kernel checkout):
cd devices/lisa/uefi
./apply.sh    # Clones Mu-Silicium, copies LisaPkg platform package

# 2. Build UEFI (in build/mu-silicium):
cd build/mu-silicium
python3 Platforms/Xiaomi/LisaPkg/DeviceBuild.py

# 3. Export UEFI files to device repo:
cd ../..
./devices/lisa/uefi/export.sh
# Copies SILICIUM_UEFI.fd, BootShim.bin, device-tree.dtb to uefi/files/
```

### Firmware Extraction
```bash
# From this repo (phone in Android, adb root):
./pull-firmware.sh   # GPU, Wi-Fi, BT, audio (tfa98xx.cnt), haptic, camera, modem
./pull-soc.sh        # SoC boot-args from /sys/firmware/fdt

# Also extract UEFI device tree and vendor drivers from vendor_boot:
# (Run on phone with root)
adb pull /dev/block/by-name/vendor_boot vendor_boot.img
# Extract device-tree.dtb from vendor_boot and copy to uefi/files/device-tree.dtb
# Extract vendor UEFI drivers to uefi/files/Binaries/lisa/
```

### Key Boot Args (from `board.dts` `boot { }` and iOS 16.5 `run-payload.bin`)
```
cpus=8 bootcpu=7 cpufreq=1 ddr=2 thermal=1 gpu=1 metal=1
metal_procs=iconservicesagent,SpringBoard,backboardd
touchscreen=1 touch_goodix=1 buttons=1 backlight=2
battery=0 wifi=0 adsp=0 sensors=0 bt=-1
ufs_native=0 speaker_probe=0 sound=0 cam=0
launchd_unsecure_cache=1 ipc_legacy=1
```

### Building the Kernel, Root Ramdisk, and Payload (WSL `archlinux`, iOS 16.5)
```bash
# 1. Build XNU kernel (in hakios-xnu-kernel):
DARWIN_SDK=/mnt/c/Users/Yash/Documents/Final_HAKIOS/xnu-12377-hakios-deps/sdk/iPhoneOS16.5.xnu.sdk \
  bash kernel/build.sh

# 2. Build root.apfs (in hakios-xnu-kernel/userland/userland):
source ../xnu-env.sh
export DARWIN_SDK=/mnt/c/Users/Yash/Documents/Final_HAKIOS/xnu-12377-hakios-deps/sdk/iPhoneOS16.5.xnu.sdk
export DARWIN_FW=/root/ios165
export ARCH=arm64
./build.sh

# 3. Build run-payload.bin (in hakios-xnu-kernel):
python3 arch/arm64/boot/mkpayload.py -o run-payload.bin \
  kernel=../xnu-12377-hakios/BUILD/obj/mach.development.bcm2837 \
  ramdisk=userland/userland/root.apfs \
  identity=run-identity.bin \
  --cmdline "loader_return_after=120 epoch=$(date +%s) cpus=8 bootcpu=7 cpufreq=1 ddr=2 thermal=1 gpu=1 metal=1 metal_procs=iconservicesagent,SpringBoard,backboardd touchscreen=1 touch_goodix=1 buttons=1 backlight=2 battery=0 wifi=0 adsp=0 sensors=0 bt=-1 ufs_native=0 speaker_probe=0 sound=0 cam=0 launchd_unsecure_cache=1 ipc_legacy=1"
```

### Hardware Verification Needed
All values marked `VERIFY` in `board.dts` must be checked against:
- `dtb_13.dtb` (device tree from lisa)
- `vendor.img` firmware blobs
- `run6.log` (HakiOS bring-up log)
- Xiaomi's lisaPkg source