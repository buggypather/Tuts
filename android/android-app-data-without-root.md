---
title: "Viewing app folders on newer Android without root"
parent: Android
nav_order: 1
---

# Viewing app folders on newer Android without root

Open **Android/data** in a file manager on a recent phone and you'll probably see an empty folder. The files are still there. Starting with Android 11, Google blocked ordinary apps from reading other apps' folders under Android/data and Android/obb, and each release since has tightened it further.

Here are three ways to get in without rooting your phone or installing a custom ROM, plus links if you want to dig deeper.

## Why the folder looks empty

- **Android 11:** file managers lost direct access to Android/data and Android/obb. Some could still ask for special access through the system's own Files component (`com.google.android.documentsui`).
- **Android 13:** where that trick still works, the file manager has to ask permission for each app's sub-folder separately, and it can't create or delete folders there.
- **Android 14:** a file manager can't even tell which folders exist, so it may list every installed app whether or not that app has a folder.
- **Device makers differ.** Some phones ship an older Files component that still allows access on 13 or 14. Others have patched it out, and Android TV often lacks it entirely.

Source: [X-plore: No access to Android/data on Android 11+](https://www.lonelycatgames.com/docs/xplore/known-problems/no-android-data)

## Way 1: a file manager with Shizuku

[Shizuku](https://shizuku.rikka.app/) lets apps use the same elevated access that ADB has, without root. You start it once using wireless debugging, and file managers that support it can then browse Android/data.

1. Install Shizuku and start it through **Wireless debugging** (the Shizuku app walks you through it).
2. Install a file manager with Shizuku support, for example:
   - **Material Files** (open source): turn on Shizuku in its settings, then browse Android/data.
   - **X-plore** (version 4.36 or later).
3. Grant the file manager Shizuku permission when asked.

Things to know:

- Shizuku stops when the phone restarts, so start it again from its app after each reboot.
- Results vary by phone. Some users report **Total Commander** (downloaded from its developer, not the Play Store) reaching Android/data on certain phones without Shizuku.
- Another trick on some phones: launch the hidden system Files activity with an app like **Activity Launcher**, which opens a built-in file manager that may reach Android/data. It depends on the device maker.

Sources: [F-Droid forum: Open source file manager that can access app data folders](https://forum.f-droid.org/t/open-source-file-manager-that-can-access-app-data-folders/33403), [X-plore: No access to Android/data](https://www.lonelycatgames.com/docs/xplore/known-problems/no-android-data)

## Way 2: ADB from a computer

The Android Debug Bridge (`adb`) comes in Google's Platform Tools for Windows, Mac and Linux, and it can read Android/data directly.

**Connect wirelessly (Android 11 and later):**

1. Turn on **Developer options**, then **Wireless debugging**.
2. Tap **Pair using pairing code** and note the IP address, port and code.
3. On the computer, in the platform-tools folder:
```
adb pair <ip>:<port>
```
   and enter the pairing code. Then connect with the address shown on the Wireless debugging screen:
```
adb connect <ip>:<port>
```

(On Android 10 and earlier, connect by USB first, then run `adb tcpip 5555` and `adb connect <phone-ip>:5555`.)

**Look around and copy files:**

```
adb shell ls /sdcard/Android/data
adb pull /sdcard/Android/data/com.example.app ./com.example.app
adb push myfile.txt /sdcard/myfile.txt
```

`adb pull` copies from the phone to the computer, and `adb push` goes the other way.

To unpair a computer later, open **Wireless debugging**, tap it under **Paired devices** and choose **Forget**.

Source: [Android Developers: Android Debug Bridge (adb)](https://developer.android.com/tools/adb)

## Way 3: your own apps' private data (developers)

Each app also has a truly private folder at `/data/data/<package>/`, where its databases and settings live. Shizuku and plain ADB can't open other apps' private folders. For apps you build yourself, Android Studio can:

**Device Explorer**

- Open **View > Tool Windows > Device Explorer** and pick your device.
- Browse `data/data/<your.package>/` for app data and `sdcard/` for user files.
- Double-click to open a file, or right-click to save, upload, delete or create files.
- It only expands the app's folder for **debuggable** builds, and you need USB or wireless debugging on.

From the command line, `adb shell run-as <your.package>` gives the same access to a debug build's private folder.

Source: [Android Developers: View on-device files with Device Explorer](https://developer.android.com/studio/debug/device-file-explorer)

**Database Inspector**

For SQLite and Room databases inside your running app:

- Open **View > Tool Windows > App Inspection**, then the **Database Inspector** tab, and pick your app's process.
- Needs a device on API level 26 (Android 8.0) or newer.
- Double-click a cell to edit it, or open a **New Query** tab to run your own SQL, including UPDATE, INSERT and DELETE.
- With **Live updates** on, tables refresh as the app changes them (and become read-only).
- Export a database as DB, SQL or CSV.
- It works with Android's built-in SQLite, not a copy of SQLite bundled inside the app.

Source: [Android Developers: Debug your database with the Database Inspector](https://developer.android.com/studio/inspect/database)

## Which should you use?

| You want to... | Use |
|---|---|
| Browse Android/data on the phone itself | Shizuku with a supporting file manager |
| Copy app files to your computer | ADB (`adb pull`) |
| Inspect your own app's files or database | Android Studio's Device Explorer or Database Inspector |
| Read another app's private `/data/data` folder | Not possible without root |

## Further reading

- [X-plore: No access to Android/data on Android 11+](https://www.lonelycatgames.com/docs/xplore/known-problems/no-android-data)
- [F-Droid forum: Open source file manager that can access app data folders](https://forum.f-droid.org/t/open-source-file-manager-that-can-access-app-data-folders/33403)
- [Android Developers: Android Debug Bridge (adb)](https://developer.android.com/tools/adb)
- [Android Developers: View on-device files with Device Explorer](https://developer.android.com/studio/debug/device-file-explorer)
- [Android Developers: Debug your database with the Database Inspector](https://developer.android.com/studio/inspect/database)
