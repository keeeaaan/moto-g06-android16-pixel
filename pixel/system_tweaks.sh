#!/usr/bin/env bash
# Non-destructive system tweaks for the Pixel-style setup (TrebleDroid AOSP 16 on lagos).
# Usage: ./system_tweaks.sh
# Requires adb and the apps from pixel/APKS.md installed; some settings need root (run `adb root` first).
set -uo pipefail

ADB=(adb)
while [ $# -gt 0 ]; do
  case "$1" in
    --serial) shift; ADB+=( -s "$1" ) ;;
    --serial=*) ADB+=( -s "${1#*=}" ) ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
  shift
done

run() { echo "+ adb shell $*"; "${ADB[@]}" shell "$@" </dev/null; }

# ---- default apps ----
run cmd role add-role-holder --user 0 android.app.role.HOME    app.lawnchair
run cmd role add-role-holder --user 0 android.app.role.SMS     com.google.android.apps.messaging
run cmd role add-role-holder --user 0 android.app.role.DIALER  com.google.android.dialer
run cmd role add-role-holder --user 0 android.app.role.BROWSER com.brave.browser_nightly

# ---- keyboard / TTS ----
run ime enable helium314.keyboard/.latin.LatinIME
run ime set helium314.keyboard/.latin.LatinIME
run settings put secure tts_default_synth com.reecedunn.espeak

# ---- Pixel feel ----
run settings put global window_animation_scale 0.5
run settings put global transition_animation_scale 0.5
run settings put global animator_duration_scale 0.5
run settings put system status_bar_show_battery_percent 1
run settings put secure show_battery_percent 1
run settings put system screen_off_timeout 2147483647
run settings put secure adaptive_sleep 0
# Lock portrait: the GSI rotation sensor mis-detects landscape on this phone.
run settings put system accelerometer_rotation 0
run settings put system user_rotation 0

# ---- privacy: no Play Protect / APK upload ----
run settings put global package_verifier_enable 0
run settings put global verifier_verify_adb_installs 0
run settings put global package_verifier_user_consent -1
run settings put global upload_apk_enable 0

# ---- Lawnchair notification access (notification dots + At a Glance "Now playing") ----
run settings put secure enabled_notification_listeners app.lawnchair/com.android.launcher3.notification.NotificationListener

echo "Done. Reboot or press Home; pick a Pixel 10 wallpaper from /sdcard/Pictures/Pixel10Wallpapers via Gallery -> Set as wallpaper."
