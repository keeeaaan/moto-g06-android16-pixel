-- Lawnchair 16 layout for the Pixel replica (5x5 grid, 5-icon dock).
-- Database: /data/data/app.lawnchair/databases/launcher_5_5_5.db  (created after switching to 5x5 in settings)
-- Run as root with the launcher stopped (see lawnchair_setup.md); keep a backup first.
-- Change package/component values if you installed different apps.

BEGIN;
DELETE FROM favorites;

-- Dock (container = -101, screen/cellX = slot 0..4)
INSERT INTO favorites (title,intent,container,screen,cellX,cellY,spanX,spanY,itemType,appWidgetId,rank,profileId,options,modified,restored) VALUES
('Phone','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.dialer;component=com.google.android.dialer/.extensions.GoogleDialtactsActivity;end',-101,0,0,0,1,1,0,-1,0,0,0,1798070100000,0),
('Messages','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.apps.messaging;component=com.google.android.apps.messaging/.ui.ConversationListActivity;end',-101,1,1,0,1,1,0,-1,0,0,0,1798070100000,0),
('Gallery','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=org.fossify.gallery;component=org.fossify.gallery/.activities.SplashActivity.Green;end',-101,2,2,0,1,1,0,-1,0,0,0,1798070100000,0),
('Brave','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.brave.browser_nightly;component=com.brave.browser_nightly/com.google.android.apps.chrome.Main;end',-101,3,3,0,1,1,0,-1,0,0,0,1798070100000,0),
('Camera','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.android.camera2;component=com.android.camera2/com.android.camera.CameraLauncher;end',-101,4,4,0,1,1,0,-1,0,0,0,1798070100000,0);

-- Home page 0 (container = -100)
INSERT INTO favorites (title,intent,container,screen,cellX,cellY,spanX,spanY,itemType,appWidgetId,rank,profileId,options,modified,restored) VALUES
('Calendar','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=org.fossify.calendar;component=org.fossify.calendar/.activities.SplashActivity.Green;end',-100,0,0,1,1,1,0,-1,0,0,0,1798070100000,0),
('Clock','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.deskclock;component=com.google.android.deskclock/com.android.deskclock.DeskClock;end',-100,0,1,1,1,1,0,-1,0,0,0,1798070100000,0),
('Weather','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=org.breezyweather;component=org.breezyweather/.ui.main.MainActivity;end',-100,0,2,1,1,1,0,-1,0,0,0,1798070100000,0),
('Files','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.apps.nbu.files;component=com.google.android.apps.nbu.files/.home.HomeActivity;end',-100,0,3,1,1,1,0,-1,0,0,0,1798070100000,0),
('Contacts','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.contacts;component=com.google.android.contacts/com.android.contacts.activities.PeopleActivity;end',-100,0,4,1,1,1,0,-1,0,0,0,1798070100000,0),
('Calculator','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.google.android.calculator;component=com.google.android.calculator/com.android.calculator2.Calculator;end',-100,0,0,2,1,1,0,-1,0,0,0,1798070100000,0),
('Organic','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=app.organicmaps.web;component=app.organicmaps.web/app.organicmaps.DownloadResourcesActivity;end',-100,0,1,2,1,1,0,-1,0,0,0,1798070100000,0),
('Notes','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=org.fossify.notes;component=org.fossify.notes/.activities.SplashActivity.Green;end',-100,0,2,2,1,1,0,-1,0,0,0,1798070100000,0),
('Aurora','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.aurora.store;component=com.aurora.store/.ComposeActivity;end',-100,0,3,2,1,1,0,-1,0,0,0,1798070100000,0),
('Settings','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;package=com.android.settings;component=com.android.settings/.Settings;end',-100,0,4,2,1,1,0,-1,0,0,0,1798070100000,0);
COMMIT;
