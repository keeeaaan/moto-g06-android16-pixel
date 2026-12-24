# Pitfalls: what goes wrong on the Moto G06 (`lagos`) and why

Everything here comes from a real end-to-end run on an XT2535-3 (`VVOB35.78-66`, Android 15 to AOSP 16 GSI, slot B).
Think of this as the notes I wish I'd had before starting - especially the first three sections.

**Jump to:** [Unlock](#unlock--bootloader) · [GSI](#gsi) · [Root](#root-kernelsu-next) · [Modules](#kernelsu-modules--mountify) · [microG](#microg) · [RAM](#ram--swap--zram) · [Lawnchair](#lawnchair--ui) · [Hardware quirks](#hardware-quirks-of-this-gsi)

## Unlock / bootloader

- **A VM cannot do the MTK handshake.** QEMU/Proxmox USB passthrough only shows the guest
  `0e8d:2000 MT65xx Preloader` for ~3-4 s; by the time the guest opens the port, the preloader no longer answers.
  Antumbra (1.0.0, 1.1.0, 2.0.0), mtkclient, libusb/usb/serial backends, unloading `cdc_acm`, two cables and every
  button combo (Vol Down, Vol Up+Vol Down, all three buttons) all failed with `Handshake failed` / no echo.
  **Fix:** run `tanuki.sh` / `flash_initboot.sh` on the Linux host (bare metal). The handshake then completes instantly.
- **Never relock** the bootloader after kaeru. **Never write the preloader manually** - both can hard-brick.
- `fastboot oem edl` is not supported on this unit; `adb reboot edl` reaches the preloader on real hardware.
- Recovery "No command" screen: hold Power, press Volume Up once → wipe menu.

## GSI

- Only GSIs with the **complete TrebleDroid patch set** are stable across reboots. Tested-good: **TrebleDroid AOSP 16
  vanilla** (`ponces/treble_aosp`) and PixelOS 16 (too heavy for 4 GB). Reported broken on 2nd boot: LineageOS 23.2,
  Voltage OS 5.11, crDroid-based builds.
- Use `arm64-ab` **vanilla**, not gapps (gapps is 3.8 GB and heavier).
- Flash from **fastbootd** (`fastboot reboot fastboot`), not bootloader fastboot: plain fastboot cannot resolve the
  logical `system` partition on this device.
- `fastboot getvar partition-size:init_boot_b` is `0x800000` (8 MiB) - the patched image must be exactly 8 MiB.

## Root (KernelSU Next)

- **kaeru blocks flashing boot partitions from fastboot**: `fastboot flash init_boot_b` (or `init_boot`) fails with
  `FAILED (remote: 'unknown reason')`, even on the active slot. fastbootd fails with `No such file or directory`
  (it can't see physical `init_boot`).
  **Fix:** use the kit's `flash_initboot.sh` (Penumbra BROM flow). It writes `init_boot_b` *and* rewrites kaeru,
  preloader and misc.
- `init_boot` must match the running kernel version. `VVOB35.78-66` exact dump isn't public; **`VVOB35.78-71-9`
  (kernel 6.6.56) works**. `VVOBS35.78-158-1` is kernel 6.6.66 - do not mix vendors/kernels.
- Never flash a prebuilt GKI `boot.img` - bootloop. Patch `init_boot` only.
- KernelSU 3.4.x patches `init_boot` as **LKM** (`android15-6.6`, "Working · LKM (GKI2)"). `su` is not in the adb
  shell's PATH until you enable **Settings → ADB Root** once (`sucompat` intercepts exec by filename; shell isn't
  allowed by default). After that `adb shell su -c …` works.
- Enabling ADB Root means `adb root` gives uid 0; turn it off when you're done if you don't want that.

## KernelSU modules / Mountify

- **KernelSU v3 has no built-in overlayfs mount.** Without a metamodule (Mountify), modules with a `system/` tree
  install "successfully" and do nothing. Install Mountify first, then reboot.
- Mountify's upstream GitHub repo (`backslashxx/mountify`) has been 404 at times; v2.0.4 zip is also mirrored on
  MMRL / `zguation-projects.github.io/ZG-R/modules/mountify/v2.0.4_204.zip`. Check the zip contents look right.
- Mountify printed `[!] CONFIG_TMPFS_XATTR fail!` and fell back to its **ext4 sparse image** mode - works fine.
- Module zips must be installed with `ksud module install`, not by unzipping into `/data/adb/modules` (system APKs
  inside need 0644/0755; PackageManager silently skips wrong permissions).
- KernelSU logs `SUSFS operation not supported` - harmless (kernel has no SUSFS).

## microG

- TrebleDroid has no signature spoofing → use **microG_no_sigspoof** (`GmsCoreMG`, `PhoneskyMG`,
  `GoogleServicesFrameworkMG` as `system/product/priv-app`), not the F-Droid microG APK.
- After installing the module + reboot, you **must** run `action.sh` in the module folder
  (`cd /data/adb/modules/microg_no_sigspoof && sh action.sh`); otherwise privileged permissions are missing.
- **Google apps that do NOT work on microG** (tested): **Google Weather** (closes immediately; GmsAuth "Not granting
  extended access"), **Google Recorder** ("keeps stopping"), **Google Calendar** (opens microG LoginActivity and
  cannot be skipped), **Google Wallpapers** (duplicate permission clash with `com.android.wallpaper` - won't install).
  Use Breezy Weather, Fossify Calendar instead and keep AOSP Camera.
- **Google Camera / Pixel Camera** APK from APKPure is 1.6 GB (universal bundle) and targets Pixel camera HALs - not
  worth trying on MT6768; AOSP `com.android.camera2` works.
- **Google Phone, Messages, Contacts, Clock, Files, Calculator do work.** Messages asks to sign in → tap
  **"Use Messages without an account"**; it later shows "Update Google Play services" → **Not now**.
- Google apps fetched from APKPure as `/b/APK/<pkg>` often fail with `INSTALL_FAILED_MISSING_SPLIT`; download the
  `/b/XAPK/<pkg>` bundle and use `adb install-multiple -r -g *.apk` after unzipping its `*.apk` members.
- `adb install -q` does not exist in AOSP adb (no quiet flag).

## RAM / swap / zram

- Stock's "RAM boost 8 GB" was zram + swap. On the GSI `zram0` appeared at first (2 GB) and then **vanished on one
  boot**: dmesg showed `zram: Unknown symbol zs_map_object` - vendor init loaded `zram.ko` without `zsmalloc.ko`
  (`[last unloaded: zsmalloc]`). `zram.ko` / `zsmalloc.ko` are in `/system/lib/modules/` (also `/system_dlkm/lib/modules/`).
- **Fix** (in `ram/swap_4gb/service.sh`): `insmod zsmalloc.ko`, `insmod zram.ko`, `echo 2147483648 >
  /sys/block/zram0/disksize`, `mkswap /dev/block/zram0`, `swapon`, then enable the 6 GB `/data/swapfile`.
  After reboot: `SwapTotal` 8,389,064 kB + `MemTotal` 3,813,848 kB = **12.2 GB**.
- Boot timing: the script waits for `sys.boot_completed`, sleeps 10 s, then `fallocate`/`mkswap`/`swapon` the 6 GB file.
  `swapon` on the 6 GB file takes ~30-40 s (takes CPU, fine). Settings may show ~9.6 GB until it finishes, then 12 GB.
- `fallocate` on `/data` (f2fs) works; `swapon` on the existing `/data/swapfile` while it's already active gives
  `Device or resource busy` - that just means it's already on.
- The guide's original 4 GB module name (`swap_4gb`) is kept for drop-in compatibility, but the size is now 6 GB.

## Lawnchair / UI

- First launch: Lawnchair migrates from AOSP Launcher3's DB (4×6 → changed to 5×5, new DB name `launcher_5_5_5.db`).
  If you edit the DB with sqlite, **stop Lawnchair first** (`am force-stop app.lawnchair`) - otherwise the running
  process may write over your edits; backup the DB before editing. `sqlite3` on device comes with toybox? No - use
  the `sqlite3` binary from Termux/Android or copy the DB off-device, edit, copy back as uid `u0_a207` with mode 660.
- Lawnchair's DB title is not always shown: labels like "Organic Maps" appear truncated to 6-8 chars
  ("Organic…", "Open Gri…") on a 720p 5-column grid regardless of DB `title`. Cosmetic only.
- `input tap` coordinates change with rotation: the GSI rotation sensor mis-detected landscape on first boot. Lock
  portrait: `settings put system accelerometer_rotation 0; settings put system user_rotation 0`.
- Screenshots are 720×1640 portrait when locked; `input` coordinates match the screenshot.
- Lawnchair "At a Glance" onboarding shows a "Welcome to Lawnchair!" card until you turn **At a Glance → Onboarding**
  OFF; then it shows Charging/date/battery. "Now playing" requires notification-listener access:
  `settings put secure enabled_notification_listeners app.lawnchair/com.android.launcher3.notification.NotificationListener`
  (`cmd notification allow_listener` returned null for us).
- `cmd wallpaper` has no set command. Set wallpapers via `am start -a android.intent.action.ATTACH_DATA -d file:///…jpg -t image/jpeg`
  → chooser → **Gallery** → ✓ → **Home and lock screen**.
- Battery % in status bar: `settings put system status_bar_show_battery_percent 1` (and `secure show_battery_percent`).
- `adb shell monkey -p <pkg> -c android.intent.category.LAUNCHER 1` is handy to open an app; if screen is off,
  `input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard`.
- Google Phone replaces `com.android.dialer` as default DIALER role; Messages replaces `com.android.messaging` as SMS.
  Set roles with `cmd role add-role-holder --user 0 android.app.role.DIALER com.google.android.dialer` etc. - this
  replaces the previous holder automatically for exclusive roles.

## Hardware quirks of this GSI

- **SIM calls can break the microphone until the next reboot** (known, unresolved GSI/vendor issue).
- **Grayscale / Bedtime blackens the screen** - the MediaTek HWC can't do colour transforms. Recover via
  `settings put system hw_overlays_disabled 0; settings put global force_gpu_rendering 0; service call SurfaceFlinger 1015 i32 0;
  service call SurfaceFlinger 1022 f 1.0; service call SurfaceFlinger 1008 i32 0` (or use the `display_guard`
  module from the HenSeries repo). Avoid grayscale features.
- AOSP 16 QS uses legacy uniform tiles; per-tile sizing is compiled off in TrebleDroid (no config to change).
- SetupWizard from the stock ROM may crash silently; harmless.

## Housekeeping / privacy

- The debloat guard list still matters if you ever go back to stock: never remove `com.google.android.sdksandbox` /
  `com.android.sdksandbox`, `com.android.devicelockcontroller`, or RRO overlays - bootloop. (On the GSI these are AOSP
  packages, not Google's; don't touch them anyway.)
- Don't commit serial numbers, settings dumps, or personal app lists to public repos.
