# Guide: Moto G06 (`lagos`) to Pixel-style Android 16

**Rooted, de-Googled and themed - the complete walk-through.**

Verified end-to-end on an **XT2535-3**, stock `VVOB35.78-66` (Android 15, kernel 6.6.56).
Read [PITFALLS.md](PITFALLS.md) first - it explains *why* several steps are done in a non-obvious way.

> **Take your time.** Steps 1-3 are the risky part (bootloader + partitions). Steps 4-9 are just installing
> modules, apps and settings - everything there is reversible.

**Steps:** [0. Prerequisites](#0-prerequisites--backups) · [1. Unlock](#1-unlock-the-bootloader-kaeru--tanuki) · [2. GSI](#2-flash-trebledroid-aosp-16-vanilla-gsi) · [3. Root](#3-root-with-kernelsu-next-lkm---patching-init_boot--brom-flash) · [4. Mountify](#4-mountify-metamodule-install-before-any-system-module) · [5. microG](#5-microg-no-signature-spoofing-needed) · [6. 12 GB RAM](#6-12-gb-ram-2-gb-zram--6-gb-swapfile) · [7. Apps & Lawnchair](#7-apps-lawnchair-16--wallpapers) · [8. Pixel extras](#8-pixel-extras-kernelsu-modules-via-mountify) · [9. Tweaks](#9-tweaks--defaults)

| Step | What | Tool / file |
|---|---|---|
| 0 | Backups & prerequisites | - |
| 1 | Unlock bootloader (kaeru/tanuki) - **native Linux only** | `HenSeries/moto-g06-crdroid` → `tools/tanuki-lagos` |
| 2 | Flash TrebleDroid AOSP 16 GSI to slot B | `ponces/treble_aosp` release |
| 3 | Patch `init_boot` with KernelSU Next and flash via BROM | KernelSU Next APK + kit's `flash_initboot.sh` |
| 4 | Mountify metamodule | `mountify-204.zip` |
| 5 | microG no-sigspoof + permissions | `microG-nosigspoof-systemless.zip` |
| 6 | 12 GB RAM module | [`ram/swap_4gb`](ram/swap_4gb/) |
| 7 | Apps, Lawnchair 16, Lawnicons, wallpapers | [`pixel/APKS.md`](pixel/APKS.md), [`pixel/lawnchair_setup.md`](pixel/lawnchair_setup.md) |
| 8 | Font / UI sounds / boot animation modules | [`pixel/MODULES.md`](pixel/MODULES.md) |
| 9 | System tweaks & defaults | [`pixel/system_tweaks.sh`](pixel/system_tweaks.sh) |

---

## 0. Prerequisites & backups

- A **native Linux** machine with USB-A/C data cable (a spare laptop, PC, Raspberry Pi, or the Proxmox **host** - anything
  running Linux on bare metal). A **VM cannot do the MTK preloader/BROM handshake**: the USB passthrough delivers the
  `0e8d:2000` preloader port too late and it times out after ~4 s. See PITFALLS.
- `adb` + `fastboot` (`apt install adb fastboot`), `python3`, `xz-utils`, `unzip`, internet.
- **Unlocking wipes the phone.** Back up everything first (for us: `adb pull /sdcard/Pictures`, app list via
  `adb shell pm list packages`, `settings list global/secure/system`). The Pixel 10 wallpapers used here were copied
  off the phone beforehand.
- Get the kit: [`HenSeries/moto-g06-crdroid`](https://github.com/HenSeries/moto-g06-crdroid) → `tools/tanuki-lagos/`
  (contains `tanuki.sh`, `bin/antumbra` 1.0.0, `bin/lagos.bin`, `bin/lamulg.bin`, `bin/preloader_lagos.bin`,
  `bin/lagos-kaeru.bin`, `flash_initboot.sh`, `full_restore.sh`, `recover.sh`).
- **Never touch the preloader partition by hand and never relock the bootloader.** Read the kit's README/GUIDE too.

## 1. Unlock the bootloader (kaeru / tanuki)

On the **host** (not a VM), with the phone **powered off** and unplugged:

```bash
cd tools/tanuki-lagos
chmod +x bin/* *.sh
sudo ./tanuki.sh
# ENTER to accept; ENTER when ready; then plug the powered-off phone in
```

The host sees `0e8d:2000` instantly, completes the handshake, dumps the preloader, erases it, reboots to BROM,
unlocks `seccfg`, writes kaeru to `lk_a`/`lk_b` + boot message + restores the preloader, and reboots to FastBoot.
Verify:

```bash
fastboot devices            # shows the phone
fastboot getvar unlocked    # unlocked: yes
fastboot getvar current-slot  # b (usually)
```

You should see the **kaeru banner** at the bottom of the FastBoot screen. Keep the kaeru LK images on both slots -
do not relock.

> If the phone is booted to Android, `adb reboot edl` also reaches the preloader - on real hardware this is fine; in a
> VM it is not. Holding **Vol Down** while plugging a powered-off phone lands in FastBoot; plain plug → charging screen;
> Vol Up+Vol Down / all buttons → preloader or "meta mode" briefly. None of those give BROM on this unit.

## 2. Flash TrebleDroid AOSP 16 (vanilla GSI)

Download `aosp-arm64-ab-vanilla-16.0-*.img.xz` from [ponces/treble_aosp releases](https://github.com/ponces/treble_aosp/releases)
(we used `aosp-arm64-ab-vanilla-16.0-20250625.img.xz`, 882 MB → 2.29 GB image). The vanilla build matters on 4 GB RAM.

```bash
xz -dkc aosp-arm64-ab-vanilla-16.0-20250625.img.xz > aosp16.img

fastboot devices                        # bootloader fastboot (22b8:2e80)
fastboot reboot fastboot                # into fastbootd (userspace)
# wait until `fastboot getvar is-userspace` = yes, `current-slot` = b
fastboot flash system aosp16.img        # writes system_b (logical partition on super)
fastboot -w                             # wipe userdata (unlock already wiped; do it anyway)
fastboot reboot
```

Wait for Android to boot (takes a minute). Enable Developer options → USB debugging if needed; on a fresh GSI adb
authorises automatically, or accept the "Allow USB debugging" prompt on the phone. Verify:

```bash
adb shell getprop sys.boot_completed         # 1
adb shell getprop ro.build.display.id        # treble_arm64_bvN-userdebug 16 BP2A.250605.031.A3 250625
adb shell uname -r                           # 6.6.56-android15-8-…
```

**Reboot once before going further** - the GSI must survive a second boot (TrebleDroid AOSP 16 does; crDroid/LineageOS
GSIs are reported unstable on this device).

## 3. Root with KernelSU Next (LKM) - patching `init_boot` + BROM flash

> Only ever patch **`init_boot`**. Never flash a prebuilt GKI `boot.img` - it bootloops this device.

We need the stock `init_boot.img` that matches the running kernel (`6.6.56`). The exact `VVOB35.78-66` dump isn't
public, but `VVOB35.78-71-9` (same kernel 6.6.56) is:

```bash
curl -sL -o init_boot.img \
  "https://gitlab.com/Android-Dumps/motorola/lagos/-/raw/lagos_g-user-15-VVOB35.78-71-9-ecbb89-release-keys/init_boot.img"
# 8,388,608 bytes, ANDROID! boot image
```

(If you have the full stock firmware for your exact build, extract its `init_boot.img` instead.)

1. Install KernelSU Next APK on the phone: `adb install -r KernelSU_Next_v3.4.2_33355-release.apk`
2. `adb push init_boot.img /sdcard/Download/init_boot.img`
3. Open **KernelSU Next** → **Not installed / Click to install** → **Select and Patch a File** → choose
   `/sdcard/Download/init_boot.img` (file picker → Recent → init_boot.img) → **Next**.
   Output: `/sdcard/Download/kernelsu_next_patched_<timestamp>.img` (KMI `android15-6.6`, "Flash success").
4. `adb pull /sdcard/Download/kernelsu_next_patched_*.img ksu_patched.img`

**Do NOT `fastboot flash init_boot_b ksu_patched.img`** - kaeru refuses it (`FAILED (remote: 'unknown reason')`) and
fastbootd can't see the physical partition (`No such file or directory`). Use the kit's BROM script:

```bash
mkdir -p /tmp/stock158
cp ksu_patched.img /tmp/stock158/init_boot.img      # path hardcoded in flash_initboot.sh
cd tools/tanuki-lagos
sudo ./flash_initboot.sh
```

`flash_initboot.sh` runs the same Penumbra/BROM dance as tanuki: dumps + erases preloader → reboot to BROM → unlock
seccfg → **write `init_boot_b`** → rewrite kaeru to `lk_a`/`lk_b`, `misc` boot message, preloader + backup → reboot
FastBoot. It prompts "Power off device, then press ENTER and connect it"; feed two ENTERs when ready.

Reboot to system (`fastboot reboot`), wait for boot, then:

- Open **KernelSU Next** → should read **Working · LKM (GKI2)** `v3.4.2`.
- Settings (gear) → enable **ADB Root**. Then `adb root` works and `/system/bin/su` appears for `adb shell su -c …`.
  (Before this, `su` is not on the shell's PATH - that's normal for KernelSU's sucompat model.)

## 4. Mountify metamodule (install BEFORE any system module)

KernelSU v3 removed built-in overlayfs mounting: any module that ships `system/` files silently does nothing without a
metamodule. Download [Mountify v2.0.4](https://github.com/backslashxx/mountify) (`mountify-204.zip`, ~542 KB;
the upstream repo may 404 - an MMRL mirror carried the same v2.0.4 build).

```bash
adb push mountify-204.zip /data/local/tmp/
adb shell 'su -c "ksud module install /data/local/tmp/mountify-204.zip"'
adb reboot
# verify: /data/adb/metamodule -> /data/adb/modules/mountify
```

## 5. microG (no signature spoofing needed)

TrebleDroid has no signature spoofing, so ordinary microG fails with `NEED_PERMISSION` on token requests.
[`microG_no_sigspoof`](https://github.com/IsHacker003/microG_no_sigspoof) transplants genuine Google signature blocks
onto microG APKs and installs them as **system** apps (GmsCoreMG, PhoneskyMG, GoogleServicesFrameworkMG).

```bash
adb push microG-nosigspoof-systemless.zip /data/local/tmp/microg.zip
adb shell 'su -c "ksud module install /data/local/tmp/microg.zip"'
adb reboot
# after boot, grant privileged permissions (skipping this leaves microG broken):
adb shell 'su -c "cd /data/adb/modules/microg_no_sigspoof && sh action.sh"'
```

Verify: `pm list packages | grep -E 'com.google.android.(gms|gsf)|com.android.vending'` and
`dumpsys package com.google.android.gms | grep -E 'versionName|pkgFlags'` → SYSTEM, v0.3.15.250932.

## 6. 12 GB RAM (2 GB zram + 6 GB swapfile)

The stock "RAM boost 8 GB" was zram. On the GSI the vendor init sometimes fails to load `zsmalloc.ko` before `zram.ko`,
so zram can disappear on a boot. The module in [`ram/swap_4gb`](ram/swap_4gb/) loads both modules itself, sets up a
2 GB zram device, and enables a 6 GB `/data/swapfile` - giving the same numbers as stock's 12 GB readout.

```bash
adb push ram/swap_4gb /data/local/tmp/
adb shell 'su -c "cp -r /data/local/tmp/swap_4gb /data/adb/modules/swap_4gb && chmod 0755 /data/adb/modules/swap_4gb/service.sh"'
adb reboot
```

Wait ~30-40 s after boot (the script waits for `sys.boot_completed`, sleeps 10 s, then mkfs/swap/mkswap/swapon):

```bash
adb shell 'su -c "cat /proc/swaps; grep -E \"MemTotal|SwapTotal\" /proc/meminfo"'
# /dev/block/zram0 partition 2097612
# /data/swapfile   file      6291452
# MemTotal: 3813848 kB / SwapTotal: 8389064 kB  ≈ 12.2 GB
```

## 7. Apps, Lawnchair 16 & wallpapers

See [`pixel/APKS.md`](pixel/APKS.md) for every app, package and source. Short version:

- **Google apps** (Phone, Messages, Contacts, Clock, Files, Calculator) come from APKPure XAPK bundles (single APKs
  fail with `INSTALL_FAILED_MISSING_SPLIT`). Install with `adb install-multiple -r -g base.apk config.*.apk`.
- **FOSS apps** come from GitHub releases / F-Droid (Lawnchair 16 beta, Lawnicons nightly, HeliBoard, Brave, Fossify
  suite, Breezy Weather, Organic Maps, F-Droid, eSpeak NG), Aurora Store from APKPure XAPK.
- **Do not keep** Google Weather / Google Recorder / Google Calendar / Google Wallpapers / Google Camera - see PITFALLS.

**Lawnchair 16** → set as Home, configure themed icons (Lawnicons + Enforce), 5×5 grid, 5-icon dock, the Pixel-style top widget, and
load the home/dock layout. Steps and the SQL are in [`pixel/lawnchair_setup.md`](pixel/lawnchair_setup.md).

**Wallpapers:** push the 12 Pixel 10 wallpapers to `/sdcard/Pictures/Pixel10Wallpapers/`. Set one as home+lock:
`am start -a android.intent.action.ATTACH_DATA -d file:///sdcard/Pictures/Pixel10Wallpapers/pixel10-1.jpg -t image/jpeg`
→ choose **Gallery** → Just once → tick ✓ → **Home and lock screen**.

## 8. Pixel extras (KernelSU modules, via Mountify)

Install all three with `ksud module install` then reboot - details/links in [`pixel/MODULES.md`](pixel/MODULES.md):

- **GoogleSansMax-Core v1.5.8** - Google Sans Flex system font.
- **Android 16 UI Sounds for AOSP** (`panther_beta-BP31.250502.008-ui_sounds.zip`) - Pixel UI sounds.
- **Miyabi Pixel Legacy Boot Animation v1.0** - Pixel boot animation (mounted at `/product/media/bootanimation*.zip`).

## 9. Tweaks & defaults

Run [`pixel/system_tweaks.sh`](pixel/system_tweaks.sh) (review it first - it sets roles/IME/TTS, 0.5× animations,
battery %, portrait lock, privacy verifier flags and Lawnchair notification access). Then optionally apply the
Lawnchair SQL layout.

After everything, **reboot and verify again**: `sys.boot_completed=1`, KernelSU "Working", microG system apps running,
`/proc/swaps` shows zram0 + swapfile, home screen layout intact.

## Rollback

- Any bad KernelSU module: delete its folder under `/data/adb/modules/` (e.g. with `adb shell su -c rm -rf …`) and reboot,
  or from the KernelSU app's Modules tab.
- Bootloop / back to stock: flash your exact stock firmware with the kit's `full_restore.sh` (Penumbra/BROM) or use
  Motorola Software Fix. `tanuki.sh` also restores kaeru + preloader if the bootloader gets stuck.
