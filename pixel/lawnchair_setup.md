# Lawnchair 16 = the Pixel look

Lawnchair 16 is a Pixel Launcher fork (Launcher3 + Pixel features). With themed icons + Lawnicons + a Pixel 10
wallpaper it looks and behaves like a Pixel.

## 1. Install & make it Home

Install `Lawnchair.16.0.0.Beta.1.0.apk` and `Lawnicons.Nightly.*.apk` (see [APKS.md](APKS.md)), then:

```bash
adb shell cmd role add-role-holder --user 0 android.app.role.HOME app.lawnchair
adb shell am start -n app.lawnchair/.LawnchairLauncher
```

The settings screen can be opened directly: `adb shell am start -n app.lawnchair/.ui.preferences.PreferenceActivity`.

## 2. Settings (tap through in Lawnchair Settings)

**General → Icons**
- **Themed icons** → **Home screen and app drawer**
- **Themed icon pack** → **Lawnicons**
- **Enforce themed icons** → ON (restyles unsupported apps too)
- Icon pack stays "System icons"; colours stay "System" (Material You follows the wallpaper)

**Home screen → Layout**
- **Home screen grid** → **5 × 5**
- **Lock home screen** → OFF
- Double tap → Sleep (default), wallpaper depth effect ON, top shadow ON

**Home screen grid (same page)** → **Dock icons → 5**
(or **Dock → Grid → Dock icons = 5**)

**At a Glance**
- **Show on home screen** → ON
- **Onboarding** → OFF (removes the "Welcome to Lawnchair!" card, shows battery/date)
- **Now playing** → ON (needs notification access, see below)
- At a Glance provider: Lawnchair

**Notification access** (for notification dots + Now playing + At a Glance):
```bash
adb shell su -c 'settings put secure enabled_notification_listeners app.lawnchair/com.android.launcher3.notification.NotificationListener'
```
(`cmd notification allow_listener` returned `null` for us; writing the secure setting directly with root worked.)

After these steps Lawnchair creates `launcher_5_5_5.db` (grid-name-based database) and
`shared_prefs/com.android.launcher3.prefs.xml` gets keys like:

```xml
<boolean name="themed_icons" value="true" />
<boolean name="drawer_themed_icons" value="true" />
<string name="pref_themedIconPackPackage">app.lawnchair.lawnicons</string>
<boolean name="pref_forceIconMonochrome" value="true" />
<int name="pref_workspaceColumns" value="5" />
<int name="pref_workspaceRows" value="5" />
<int name="pref_hotseatColumns" value="5" />
<int name="pref_hotseatColumnsUnfolded" value="5" />
```

## 3. Home-screen & dock layout (optional, exact replica)

Use `adb shell input tap/swipe` in the UI, or load [lawnchair_layout.sql](lawnchair_layout.sql):

```bash
# 0) In Lawnchair: set grid 5x5 + dock 5 FIRST so the DB is launcher_5_5_5.db
adb push lawnchair_layout.sql /data/local/tmp/lawnchair_layout.sql
adb shell 'am force-stop app.lawnchair'
adb shell 'su -c "cp /data/data/app.lawnchair/databases/launcher_5_5_5.db /data/local/tmp/launcher_backup.db; \
  rm -f /data/data/app.lawnchair/databases/launcher_5_5_5.db-journal; \
  sqlite3 /data/data/app.lawnchair/databases/launcher_5_5_5.db < /data/local/tmp/lawnchair_layout.sql; \
  chown u0_a207:u0_a207 /data/data/app.lawnchair/databases/launcher_5_5_5.db; \
  chmod 660 /data/data/app.lawnchair/databases/launcher_5_5_5.db"'
adb shell 'am start -n app.lawnchair/.LawnchairLauncher'
```

Result (matches `docs/home.png`):

- Row 1: Calendar (Fossify), Clock (Google), Weather (Breezy), Files (Google), Contacts (Google)
- Row 2: Calculator (Google), Organic (Organic Maps), Notes (Fossify Notes), Aurora (Aurora Store), Settings
- Dock: Phone (Google), Messages (Google), Gallery (Fossify), Brave, Camera (AOSP `com.android.camera2`)
- Search bar at the bottom, At a Glance at the top, 5×5 grid

Notes:
- If you use different apps, edit the intent strings in the SQL (`package=` and `component=`); you can get any
  launcher component with
  `adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER <pkg>`.
- The `title` column is advisory: Lawnchair may show the app's own label instead (labels truncate to a few characters
  on the 720p 5-column grid: "Organic…", "Open Gri…").
- Always keep the DB backup; if Lawnchair misbehaves, push the backup back (same chown/chmod) or clear app data.

## 4. Wallpaper

Push the 12 Pixel 10 wallpapers (official wallpapers, `pixel10-1.jpg` … `pixel10-15.jpg`) to
`/sdcard/Pictures/Pixel10Wallpapers/`, then set one:

```bash
adb shell am start -a android.intent.action.ATTACH_DATA \
  -d file:///sdcard/Pictures/Pixel10Wallpapers/pixel10-1.jpg -t image/jpeg
# tap: Gallery → Just once → ✓ (top right) → Home and lock screen
```

Material You colours follow the wallpaper automatically (`settings get secure theme_customization_overlay_packages`
→ `color_source:home_wallpaper`).
