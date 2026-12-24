# KernelSU modules (installed via `ksud module install`, mounted by Mountify)

Install all of these after Mountify is active. Reboot once after installing.

| Module (id) | Zip / release | What it does | Source |
|---|---|---|---|
| `android-16-ui-sounds` | `panther_beta-BP31.250502.008-ui_sounds.zip` (0.96 MB) | Replaces AOSP UI sounds with Pixel Android 16 sounds | [AvinashReddy3108/magisk-Google_Pixel_Android_16_UI_sounds](https://github.com/AvinashReddy3108/magisk-Google_Pixel_Android_16_UI_sounds) release `1` |
| `Miyabi-Pixel-Legacy-Boot-Animation` | `Pixel-Legacy-boot-animation-v1.0.zip` (6.2 MB) | Pixel boot animation (`/product/media/bootanimation.zip` + `bootanimation-dark.zip`) | [E-Vertin/Pixel-boot-animation-magisk](https://github.com/E-Vertin/Pixel-boot-animation-magisk) tag `v1.0_Legacy-boot-animation` |
| `google_sans_max` | `GoogleSansMax-Core.zip` (55 MB) | Google Sans Flex system font (variable weights), Noto CJK | [TsinbeiLabs/GoogleSansMax](https://github.com/TsinbeiLabs/GoogleSansMax) release `v1.5.8` |

Install:

```bash
adb push <zip> /data/local/tmp/
adb shell 'su -c "ksud module install /data/local/tmp/<zip>"'
adb reboot
```

Verify after reboot:

```bash
adb shell 'su -c "ls /data/adb/modules/"'                # android-16-ui-sounds, google_sans_max, Miyabi-…, microg_no_sigspoof, mountify, swap_4gb
adb shell 'su -c "ls /system/fonts | grep -i GoogleSans"' # GoogleSansFlex-Regular.ttf
adb shell 'su -c "ls /product/media | grep -i boot"'      # bootanimation.zip, bootanimation-dark.zip
```

Notes:
- The boot animation zip is authored for 1080×2280; on the 720×1640 panel Android centres it (minor scaling). It
  works, though it may not fill every pixel. Swap `/product/media/bootanimation.zip` if you want a native-res one.
- GoogleSansMax is safe to remove if you prefer Roboto: delete `/data/adb/modules/google_sans_max` (or disable in
  KernelSU) and reboot.
- Mountify (metamodule) itself: `mountify-204.zip`, [backslashxx/mountify](https://github.com/backslashxx/mountify)
  v2.0.4 (mirror: `https://zguation-projects.github.io/ZG-R/modules/mountify/v2.0.4_204.zip`). On this kernel it
  falls back to ext4 sparse-image mode (`CONFIG_TMPFS_XATTR fail` warning is harmless).
