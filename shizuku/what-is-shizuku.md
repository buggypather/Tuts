---
title: "What Shizuku is and why apps use it"
parent: Shizuku
nav_order: 1
---

# What Shizuku is and why apps use it

**Shizuku** is a free, open-source Android app that lets other apps use the same extra access that ADB has, without rooting your phone. File managers use it to open Android/data, app managers use it to freeze or remove system apps, and installers use it to update apps without asking every time.

This guide explains what it does, how it starts, why it stops after a reboot, and which apps use it.

## The problem it solves

Normal apps are boxed in. They can't change most system settings, install apps silently, or read other apps' folders. Some of those things are possible from a computer with **ADB**, because ADB runs commands as the special **shell** user, which has more permissions than an app.

Before Shizuku, an app that wanted those powers needed **root** and ran commands through `su`. That works, but it's slow, unreliable, and limited to whatever commands happen to be on the phone. And most people don't want to root their phone.

## How it works

1. You start Shizuku using ADB (or root). That launches a small background service, the **Shizuku server**, with ADB's (or root's) permissions.
2. An app that supports Shizuku asks for permission, much like asking for camera or location access. You approve or deny it.
3. When the app wants to do something privileged, it sends the request to the Shizuku server, which passes it on to Android's own system services.
4. Android checks who's asking, sees the shell user (or root), and allows it.

Because the app talks to Android's system services directly instead of running shell commands, it's fast and reliable. ([ADB basics](../android/adb-basics.html) explains ADB itself.)

## What it can and can't do

| With Shizuku started via ADB, an app can... | It can't... |
|---|---|
| Do what an `adb shell` command can, such as freezing or removing system apps for your user, or granting some special permissions | Do root-only things, such as reading another app's private `/data/data` folder |
| Install and update apps without a prompt each time | Survive a reboot on its own (see below) |
| Reach Android/data on some phones, through file managers that support it | Do anything for an app you haven't approved |

If your phone is rooted and Shizuku is started with root, apps get root-level access instead.

## Three ways to start it

### 1. Wireless debugging (Android 11 and later, no computer)

This is how most people use it.

1. Install Shizuku and allow it to show notifications (the pairing code goes in a notification).
2. Turn on Developer options and connect to Wi-Fi (see [Developer options worth knowing](../android/developer-options-worth-knowing.html)).
3. In Shizuku, start pairing. Then in **Developer options > Wireless debugging**, tap **Pair device with pairing code** and type the code into Shizuku's notification. You only pair once.
4. Back in Shizuku, tap **Start**.

If it won't start, try turning Wireless debugging off and on again.

### 2. From a computer with ADB (any version, the only no-root way on Android 10 and earlier)

Connect with ADB (see [ADB basics](../android/adb-basics.html)), then run:

```
adb shell sh /sdcard/Android/data/moe.shizuku.privileged.api/start.sh
```

That command works with Shizuku 11.2.0 and later. Open the Shizuku app once first so the start script exists.

### 3. Root

On a rooted phone, just tap Start in Shizuku. Let Shizuku run in the background if it doesn't come back after a reboot.

## Why you have to start it again after a reboot

Without root, Shizuku only lives as long as the ADB session that started it. Restart the phone and the server is gone, so apps that rely on it stop working until you start it again. This is an Android limit, not a bug.

To make that less tedious:

- Add the **Wireless debugging** Quick Settings tile, so it's one tap to turn on.
- Use the Termux script in [How to start Shizuku when Wireless debugging is active]({{ '/termux-scripts/start-shizuku.html' | relative_url }}) to start it automatically.

## Phone-specific quirks

Some makers add their own restrictions. The Shizuku manual lists these fixes:

- **Xiaomi / POCO (MIUI):** set the notification style to "Android", and turn on **USB debugging (Security options)** in Developer options.
- **OPPO / OnePlus (ColorOS):** turn off **Permission monitoring** in Developer options.
- **Huawei (EMUI):** turn on **Allow ADB debugging options in "Charge only" mode**.
- **Meizu (Flyme):** turn off **Flyme payment protection**.
- **GrapheneOS:** you may need to turn off **Secure app spawning**.

## Apps that use Shizuku

A few well-known examples:

- **Material Files:** an open-source file manager that can browse Android/data with Shizuku.
- **Obtainium:** gets app updates straight from where developers publish them (such as GitHub), and can install them without a prompt.
- **InstallerX Revived:** a replacement app installer.
- **Key Mapper:** changes what your phone's buttons do.
- **System UI Tuner:** views and changes hidden system settings.
- **Taskbar:** a desktop-style start menu and taskbar; Shizuku unlocks extra features.
- **RootlessJamesDSP:** system-wide audio effects without root.

For many more, see the community **awesome-shizuku** list, sorted into categories such as file management, privacy, automation and customisation. Its author also makes **ShizuStore**, an app store for Shizuku apps.

## Where to get it, and a note on versions

The official Shizuku app is on Google Play and on its GitHub releases page, and is also listed in IzzyOnDroid's F-Droid repository.

As of late 2026, the awesome-shizuku list notes that the official app hasn't been updated in over a year and is reported broken on Android 17, and it lists community forks that carry fixes. If you're on Android 17 and Shizuku won't work, check that list. Uninstall your current Shizuku before installing a fork, or the installs may clash.

If your phone is rooted with Magisk, **Sui** is a Magisk module from the same developers that offers the same API to apps.

## Stay safe

An app you approve in Shizuku gets the same power as an ADB command. Only approve apps you trust, and review your approved apps in Shizuku now and then. When you don't need it, you can simply leave Shizuku stopped.

## Sources

These pages were used to check the facts in this article:

- [Shizuku user manual](https://shizuku.rikka.app/guide/setup/) (start methods, reboot behaviour, start command, phone-specific fixes)
- [Shizuku on GitHub](https://github.com/RikkaApps/Shizuku) (how it works)
- [Shizuku-API on GitHub](https://github.com/RikkaApps/Shizuku-API) (how apps ask for permission, Sui)
- [Shizuku download page](https://shizuku.rikka.app/download/)
- [awesome-shizuku](https://github.com/timschneeb/awesome-shizuku) (apps that use Shizuku, note on the official app and forks)

## Further reading

- [ShizuStore on GitHub](https://github.com/timschneeb/ShizuStore)
- [Viewing app folders on newer Android without root](../android/android-app-data-without-root.html)
- [How to start Shizuku when Wireless debugging is active]({{ '/termux-scripts/start-shizuku.html' | relative_url }})
