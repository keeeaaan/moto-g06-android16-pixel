# Moto G06 2025 (`lagos`) → Pixel 10-style Android 16

Turn a stock Motorola **Moto G06 2025** (MediaTek Helio G81, 4 GB RAM, Android 15, locked bootloader) into a rooted,
de-Googled **Android 16** phone with a Pixel 10 look, **microG**, **KernelSU Next**, and **12 GB of effective RAM**.

> Built and verified on an **XT2535-3**, build `VVOB35.78-66` (kernel 6.6.56). Other `lagos` models
> (XT2535-1/2/14/…) should behave the same — see [PITFALLS.md](PITFALLS.md) before you start.

## What you end up with

| Layer | What |
|---|---|
| Bootloader | **kaeru** (via `tanuki.sh` / Penumbra), `unlocked: yes`, slot B |
| ROM | **TrebleDroid AOSP 16 vanilla GSI** (`ponces/treble_aosp`, `arm64-ab`, boot image `…20250625`) on `system_b` |
| Root | **KernelSU Next v3.4.2** (LKM mode, KMI `android15-6.6`), patched `init_boot_b`, ADB root enabled |
| Module mounting | **Mountify v2.0.4** metamodule (required by KernelSU v3 for any module with a `system/` tree) |
| Google services | **microG no-sigspoof v1.23** (`GmsCoreMG` / `PhoneskyMG` / `GoogleServicesFrameworkMG`) as system apps |
| RAM | 3.6 GB physical + **2 GB zram** + **6 GB swapfile** = **12 GB total** (`MemTotal` 3,813,848 kB + `SwapTotal` 8,389,064 kB) |
| Launcher | **Lawnchair 16.0.0-beta1.0** (Pixel Launcher fork): 5×5 grid, 5-icon dock, **Lawnicons** themed icons everywhere, At a Glance, Material You colours |
| Wallpaper | Pixel 10 stock wallpaper home + lock, all 12 Pixel 10 wallpapers in `/sdcard/Pictures/Pixel10Wallpapers` |
| Apps | Google Phone, Messages, Contacts, Clock, Files, Calculator (all work on microG) + FOSS suite (Aurora Store, F-Droid, Brave, Fossify, HeliBoard, eSpeak NG, Breezy Weather, Organic Maps) |
| Extras | **Google Sans Flex** system font, **Pixel Android 16 UI sounds**, **Pixel boot animation**, battery % in status bar, 0.5× animations |

*(Google Weather, Recorder and Calendar are intentionally absent — they crash or require a real Google account under
microG. Calendar and Weather are covered by Fossify Calendar and Breezy Weather.)*

## Repo map

| File | Contents |
|---|---|
| [GUIDE.md](GUIDE.md) | The full step-by-step: unlock → GSI → root → Mountify → microG → 12 GB RAM → Pixel replica |
| [PITFALLS.md](PITFALLS.md) | Everything that wasted our time, so it doesn't waste yours |
| [pixel/APKS.md](pixel/APKS.md) | Every app with package, version and where to download it |
| [pixel/lawnchair_setup.md](pixel/lawnchair_setup.md) | Lawnchair config, prefs, home-screen layout SQL, notification access |
| [pixel/MODULES.md](pixel/MODULES.md) | Font / UI sounds / boot animation KernelSU modules and links |
| [ram/swap_4gb/](ram/swap_4gb/) | Drop-in KernelSU module: 2 GB zram + 6 GB swapfile = 12 GB RAM |
| [pixel/system_tweaks.sh](pixel/system_tweaks.sh) | Roles, IME, TTS, animations, privacy flags (non-destructive; review before running) |
| [pixel/lawnchair_layout.sql](pixel/lawnchair_layout.sql) | SQLite edits for the Pixel-style home-screen/dock layout |

## Quick start

1. Read [GUIDE.md](GUIDE.md) once, then [PITFALLS.md](PITFALLS.md).
2. Unlock with the `tanuki-lagos` kit from [HenSeries/moto-g06-crdroid](https://github.com/HenSeries/moto-g06-crdroid/tree/main/tools/tanuki-lagos)
   **on native Linux hardware** (a laptop/PC, or the Proxmox host itself — **not** inside a VM).
3. Flash the TrebleDroid AOSP 16 vanilla GSI to `system_b` in fastbootd.
4. Patch `init_boot` with KernelSU Next and flash it via the kit's `flash_initboot.sh` (BROM) — fastboot is blocked by kaeru.
5. Install Mountify, then microG no-sigspoof, then run its `action.sh`.
6. Install `ram/swap_4gb` for 12 GB RAM.
7. Install the apps/modules from `pixel/` and apply the Lawnchair layout.

## Credits

None of this is possible without these projects — go star them:
[r0rt1z2/kaeru](https://github.com/R0rt1z2/kaeru) · [shomykohai/penumbra](https://github.com/shomykohai/penumbra) ·
[ponces/treble_aosp](https://github.com/ponces/treble_aosp) · [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) ·
[backslashxx/mountify](https://github.com/backslashxx/mountify) ·
[IsHacker003/microG_no_sigspoof](https://github.com/IsHacker003/microG_no_sigspoof) ·
[LawnchairLauncher/lawnchair](https://github.com/LawnchairLauncher/lawnchair) · [Lawnicons](https://github.com/LawnchairLauncher/lawnicons) ·
[HenSeries/moto-g06-crdroid](https://github.com/HenSeries/moto-g06-crdroid) ·
[TsinbeiLabs/GoogleSansMax](https://github.com/TsinbeiLabs/GoogleSansMax) ·
[AvinashReddy3108](https://github.com/AvinashReddy3108/magisk-Google_Pixel_Android_16_UI_sounds) ·
[E-Vertin](https://github.com/E-Vertin/Pixel-boot-animation-magisk) · and F-Droid / Fossify / Breezy / Organic Maps.

## License

MIT (see [LICENSE](LICENSE)). No warranty — unlocking wipes your phone and can brick it if you ignore the warnings.
