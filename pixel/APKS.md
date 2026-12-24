# Apps & where they came from

All APKs were installed with `adb install -r -g <apk>` (single APK) or, for APKPure bundles, unzipped and installed
with `adb install-multiple -r -g *.apk`. `-g` grants runtime permissions on install.

## Google apps (work on microG)

| App | Package | Tested version | Source |
|---|---|---|---|
| Phone by Google | `com.google.android.dialer` | 250.0.1037633866-go | APKPure `/b/APK/` |
| Google Messages | `com.google.android.apps.messaging` | messages.android_20261203_04_RC03 | APKPure `/b/XAPK/` |
| Google Contacts | `com.google.android.contacts` | latest XAPK | APKPure `/b/XAPK/` |
| Google Clock | `com.google.android.deskclock` | latest XAPK | APKPure `/b/XAPK/` |
| Files by Google | `com.google.android.apps.nbu.files` | latest | APKPure `/b/APK/` |
| Google Calculator | `com.google.android.calculator` | latest | APKPure `/b/APK/` |

Download pattern (from a network that can reach APKPure):

```bash
curl -sL -A "Mozilla/5.0 (X11; Linux x86_64) Chrome/126" \
  "https://d.apkpure.com/b/XAPK/<package>?version=latest" -o <package>.xapk
mkdir x && unzip -q <package>.xapk '*.apk' -d x && adb install-multiple -r -g x/*.apk
```

First-run notes:
- **Messages**: tap **Use Messages without an account**; later "Update Google Play services" → **Not now**.
- **Contacts/Phone/Clock/Files/Calculator** open directly.
- **Do NOT install**: Google Weather, Google Recorder, Google Calendar, Google Wallpapers, Google Camera — see
  [../PITFALLS.md](../PITFALLS.md).

## FOSS apps

| App | Package | Version | Source |
|---|---|---|---|
| Lawnchair | `app.lawnchair` | 16.0.0-beta1.0 (`Lawnchair.16.0.0.Beta.1.0.apk`) | GitHub `LawnchairLauncher/lawnchair` release `v16.0.0-beta1.0` |
| Lawnicons | `app.lawnchair.lawnicons` | nightly (`Lawnicons.Nightly.4394e55.apk`) | GitHub `LawnchairLauncher/lawnicons` release `nightly` |
| HeliBoard | `helium314.keyboard` | 4.3-beta2 release | GitHub `Helium314/HeliBoard` release `v4.3-beta2` |
| eSpeak NG | `com.reecedunn.espeak` | F-Droid vc 22 | `https://f-droid.org/repo/com.reecedunn.espeak_22.apk` |
| F-Droid | `org.fdroid.fdroid` | latest | `https://f-droid.org/F-Droid.apk` |
| Aurora Store | `com.aurora.store` | latest | APKPure XAPK |
| Brave | `com.brave.browser_nightly` | 1.104.20 arm64 universal | GitHub `brave/brave-browser` release asset `Bravearm64Universal.apk` |
| Breezy Weather | `org.breezyweather` | 6.2.3 arm64-v8a standard | GitHub `breezy-weather/breezy-weather` |
| Organic Maps | `app.organicmaps.web` | 2026.12.23-1-android (`…-web-release.apk`) | GitHub `organicmaps/organicmaps` |
| Fossify Messages | `org.fossify.messages` | 1.10.3 | GitHub `FossifyOrg/Messages` |
| Fossify Phone | `org.fossify.phone` | 1.11.1 | GitHub `FossifyOrg/Phone` |
| Fossify Contacts | `org.fossify.contacts` | 1.6.0 | GitHub `FossifyOrg/Contacts` |
| Fossify Gallery | `org.fossify.gallery` | 1.14.3 arm64 | GitHub `FossifyOrg/Gallery` |
| Fossify Calendar | `org.fossify.calendar` | 1.12.2 | GitHub `FossifyOrg/Calendar` |
| Fossify Clock | `org.fossify.clock` | 1.6.0 | GitHub `FossifyOrg/Clock` |
| Fossify Files | `org.fossify.filemanager` | 1.6.5 | GitHub `FossifyOrg/File-Manager` |
| Fossify Notes | `org.fossify.notes` | 1.7.0 | GitHub `FossifyOrg/Notes` |
| Fossify Math | `org.fossify.math` | F-Droid vc 10 | `https://f-droid.org/repo/org.fossify.math_10.apk` |

Fossify duplicates stay in the app drawer; only Gallery and Calendar are used on the home screen (the rest are
handy if you prefer FOSS over the Google apps).

## Kernel / system modules (not apps)

- **KernelSU Next v3.4.2** (`KernelSU_Next_v3.4.2_33355-release.apk`, GitHub `KernelSU-Next/KernelSU-Next`) — manager.
- **Mountify v2.0.4** — `mountify-204.zip` (see [MODULES.md](MODULES.md)).
- **microG no-sigspoof v1.23** — `microG-nosigspoof-systemless.zip` from `IsHacker003/microG_no_sigspoof`.
- **Font / UI sounds / boot animation** — see [MODULES.md](MODULES.md).
