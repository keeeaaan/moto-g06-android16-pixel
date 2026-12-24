<div align="center">

<img src="docs/banner.svg" alt="Moto G06 -> Pixel-style Android 16" width="100%">

# Moto G06 (2025) -> Pixel-style Android 16

**Turn a budget Moto G06 into a rooted, de-Googled, Pixel 10-looking Android 16 phone.**

[![Android 16](https://img.shields.io/badge/Android-16-3DDC84?style=flat-square&logo=android&logoColor=white)](#)
[![Device](https://img.shields.io/badge/device-Moto%20G06%202025%20(lagos)-0078D4?style=flat-square)](#)
[![ROM](https://img.shields.io/badge/ROM-TrebleDroid%20AOSP%2016-167C80?style=flat-square)](#)
[![Root](https://img.shields.io/badge/root-KernelSU%20Next%20v3.4.2-FF6B00?style=flat-square)](#)
[![microG](https://img.shields.io/badge/services-microG%20(no%20sigspoof)-3F51B5?style=flat-square)](#)
[![RAM](https://img.shields.io/badge/RAM-12%20GB%20total-8E44AD?style=flat-square)](#)
[![License](https://img.shields.io/badge/license-MIT-2ea44f?style=flat-square)](LICENSE)

</div>

---

I built this for my own Moto G06 (XT2535-3, `lagos`, 4 GB RAM) and wrote down every step, every file that worked,
and every dead end that didn't. There isn't another single guide that takes this phone from a locked Android 15
build to a stable, rooted, de-Googled, Pixel-styled Android 16 - so this is everything I learned, written up properly.

**Tested on:** XT2535-3, stock `VVOB35.78-66` (kernel 6.6.56), bootloader locked at the start, every step below
verified on the actual handset and across multiple reboots.

## What you get

| | Result |
|---|---|
| **Bootloader** | Unlocked with **kaeru** (via `tanuki.sh` / Penumbra), still on slot B |
| **ROM** | **TrebleDroid AOSP 16 vanilla GSI** (`ponces/treble_aosp`, `arm64-ab`, 2025-06-25 build) |
| **Root** | **KernelSU Next v3.4.2** in LKM mode (KMI `android15-6.6`), patched `init_boot_b`, ADB root working |
| **Modules** | **Mountify v2.0.4** metamodule plus microG, RAM, font, UI sounds and boot animation modules |
| **Google services** | **microG no-sigspoof v1.23** (`GmsCoreMG`, `PhoneskyMG`, `GoogleServicesFrameworkMG`) as system apps |
| **Memory** | 3.6 GB physical + **2 GB zram** + **6 GB swapfile** = **12 GB total** (`MemTotal` 3,813,848 kB + `SwapTotal` 8,389,064 kB) |
| **Launcher** | **Lawnchair 16.0.0-beta1.0** (Pixel Launcher fork): 5x5 grid, 5-icon dock, **Lawnicons** themed icons, the Pixel-style top widget, Material You colours |
| **Look & feel** | Pixel 10 wallpaper (home + lock, all 12 stock wallpapers on device), **Google Sans Flex** system font, **Pixel Android 16 UI sounds**, **Pixel boot animation**, battery %, 0.5x animations |
| **Apps** | Google Phone, Messages, Contacts, Clock, Files and Calculator (all working on microG), plus FOSS favourites: Aurora Store, F-Droid, Brave, Fossify suite, HeliBoard, eSpeak NG, Breezy Weather, Organic Maps |

> **Heads-up:** Google Weather, Google Recorder, Google Calendar, Google Wallpapers and Google Camera are
> intentionally *not* part of the setup. The first three crash or demand a real Google account under microG, and
> the last two aren't compatible with this phone. Calendar and Weather are handled by Fossify Calendar and Breezy
> Weather. Details in [PITFALLS.md](PITFALLS.md).

## How it fits together

```text
┌─────────────────────────────────────────────┐
│  Pixel 10 look                              │  Lawnchair 16 + Lawnicons + Pixel 10 wallpaper
├─────────────────────────────────────────────┤
│  Pixel apps (Phone, Messages, Contacts...)  │  installed from APKPure XAPK bundles
├─────────────────────────────────────────────┤
│  microG no-sigspoof v1.23 (system apps)     │  mounted via Mountify
├─────────────────────────────────────────────┤
│  KernelSU Next v3.4.2  +  Mountify v2.0.4   │  patched init_boot_b (LKM)
├─────────────────────────────────────────────┤
│  TrebleDroid AOSP 16 vanilla GSI            │  system_b
├─────────────────────────────────────────────┤
│  Stock firmware / vendor (kernel 6.6.56)    │  untouched, slot B
├─────────────────────────────────────────────┤
│  kaeru bootloader (unlocked, never relock)  │  lk_a / lk_b
└─────────────────────────────────────────────┘
```

## What's in the repo

| File | What's inside |
|---|---|
| [GUIDE.md](GUIDE.md) | The full step-by-step: unlock -> GSI -> root -> Mountify -> microG -> 12 GB RAM -> Pixel replica |
| [PITFALLS.md](PITFALLS.md) | Every trap we hit and why it happens - read this before flashing anything |
| [pixel/APKS.md](pixel/APKS.md) | Every app with package name, tested version and download source |
| [pixel/lawnchair_setup.md](pixel/lawnchair_setup.md) | Lawnchair 16 settings, prefs and the home/dock layout SQL |
| [pixel/MODULES.md](pixel/MODULES.md) | Font, UI sounds and boot animation modules with links and versions |
| [pixel/system_tweaks.sh](pixel/system_tweaks.sh) | Roles, keyboard, TTS, animations, privacy flags and notification access |
| [ram/swap_4gb/](ram/swap_4gb/) | KernelSU module: 2 GB zram + 6 GB swapfile = 12 GB RAM |
| [pixel/lawnchair_layout.sql](pixel/lawnchair_layout.sql) | SQLite layout for the Pixel-style home screen and dock |

## The short version

1. Read [GUIDE.md](GUIDE.md) once, then skim [PITFALLS.md](PITFALLS.md).
2. Grab the `tanuki-lagos` kit from [HenSeries/moto-g06-crdroid](https://github.com/HenSeries/moto-g06-crdroid/tree/main/tools/tanuki-lagos).
3. Run `tanuki.sh` on **native Linux hardware** - a laptop, desktop, or even the Proxmox host itself. Not inside a VM.
4. Flash the TrebleDroid AOSP 16 vanilla GSI to `system_b` from fastbootd.
5. Patch `init_boot` with KernelSU Next and flash it with the kit's `flash_initboot.sh` (BROM). Fastboot is blocked by kaeru.
6. Install Mountify, then microG no-sigspoof, then run its `action.sh`.
7. Install `ram/swap_4gb` for the 12 GB RAM setup.
8. Install the apps and modules from `pixel/`, then apply the Lawnchair layout.

## What it was tested on

| Item | Value |
|---|---|
| Phone | Motorola Moto G06 2025, XT2535-3 (`lagos`) |
| Stock build | `VVOB35.78-66`, Android 15, kernel `6.6.56-android15-8-g6b912334b83f` |
| GSI build | `treble_arm64_bvN-userdebug 16 BP2A.250605.031.A3 250625` |
| Active slot | `b` |
| Reboots | Passed every reboot check during setup (GSI, KernelSU, microG, zram/swapfile, all modules) |
| RAM proof | `MemTotal: 3813848 kB` + `SwapTotal: 8389064 kB` (~12.2 GB) |
| Packages | 265 on user 0 at the end |

## Things worth knowing

- **Never relock the bootloader** and never write the preloader by hand.
- A SIM call can mute the microphone until the next reboot - a known GSI quirk on this phone, not something this guide introduces.
- Avoid grayscale / Bedtime screen modes: the MediaTek display controller blackens the panel. Recovery commands are in [PITFALLS.md](PITFALLS.md).
- The swapfile takes roughly 30-40 seconds after boot to mount, so Settings may briefly show ~9.6 GB instead of 12 GB.
- Google apps may complain about an old Play Services version. That's microG doing its job - tap "Not now".

## Credits

This is standing on the shoulders of some brilliant open-source work - please go star these projects:

[r0rt1z2/kaeru](https://github.com/R0rt1z2/kaeru) -
[shomykohai/penumbra](https://github.com/shomykohai/penumbra) -
[ponces/treble_aosp](https://github.com/ponces/treble_aosp) -
[KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) -
[backslashxx/mountify](https://github.com/backslashxx/mountify) -
[IsHacker003/microG_no_sigspoof](https://github.com/IsHacker003/microG_no_sigspoof) -
[LawnchairLauncher/lawnchair](https://github.com/LawnchairLauncher/lawnchair) -
[Lawnicons](https://github.com/LawnchairLauncher/lawnicons) -
[HenSeries/moto-g06-crdroid](https://github.com/HenSeries/moto-g06-crdroid) -
[TsinbeiLabs/GoogleSansMax](https://github.com/TsinbeiLabs/GoogleSansMax) -
[AvinashReddy3108](https://github.com/AvinashReddy3108/magisk-Google_Pixel_Android_16_UI_sounds) -
[E-Vertin](https://github.com/E-Vertin/Pixel-boot-animation-magisk) -
and the F-Droid, Fossify, Breezy Weather and Organic Maps teams.

## License

[MIT](LICENSE). No warranty - unlocking wipes your phone and ignoring the warnings can brick it. You know the drill.
