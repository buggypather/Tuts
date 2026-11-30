---
title: "ADB basics"
parent: Android
nav_order: 4
---

# ADB basics: install apps, take screenshots and read logs

**ADB** (Android Debug Bridge) is a command-line tool that lets a computer control an Android phone: install apps, copy files, take screenshots, record the screen and read the system log. It's also what Shizuku and many "no root needed" tricks are built on.

This guide gets you connected and walks through the commands you'll use most. No root needed.

## How it works, in one paragraph

ADB has three parts. The **client** is the `adb` command you type. The **server** runs quietly in the background on your computer and keeps track of connected phones. The **daemon** (`adbd`) runs on the phone and carries out the commands. You only ever deal with the client; the other two start by themselves.

## Get ADB

- **Windows, Mac or Linux:** download **SDK Platform-Tools** from Google, unzip it, and open a terminal in the `platform-tools` folder. On Windows, that's PowerShell or Command Prompt; type `.\adb` instead of `adb` in PowerShell unless you've added the folder to your PATH.
- **On the phone itself, in Termux:** run `pkg install android-tools`. Termux talks to the same phone over Wireless debugging, using the address `127.0.0.1`.

Check it works:

```
adb version
```

## Connect your phone

First turn on Developer options (see [Developer options worth knowing](developer-options-worth-knowing.html)).

### Over USB

1. Turn on **USB debugging** in Developer options.
2. Plug the phone into the computer.
3. On the phone, accept the prompt to allow USB debugging from this computer.

### Over Wi-Fi (Android 11 and later)

1. Put the phone and computer on the same Wi-Fi network.
2. On the phone, turn on **Wireless debugging**, tap the words **Wireless debugging**, then **Pair device with pairing code** (or *Pair using pairing code*).
3. On the computer, pair using the IP address and port shown in the pairing box, then type the code when asked:

```
adb pair 192.168.1.20:37123
```

4. Then connect, using the IP address and port shown on the main **Wireless debugging** screen (it's a different port from the pairing one):

```
adb connect 192.168.1.20:41567
```

You only pair once. After that, `adb connect` is enough, though the port changes each time Wireless debugging is turned on.

(Android 10 and earlier: connect by USB first, run `adb tcpip 5555`, unplug, then `adb connect <phone-ip>:5555`.)

### Check the connection

```
adb devices -l
```

Each phone is listed with a state:

- **device:** connected and ready.
- **offline:** connected but not responding. Unplug, or run `adb kill-server` and try again.
- **unauthorized:** the phone hasn't accepted this computer yet. Look for the prompt on the phone's screen.

If more than one phone or emulator is connected, add `-s` and the serial from that list to every command, for example `adb -s 192.168.1.20:41567 shell`.

## Install and remove apps

Install an APK file from your computer:

```
adb install myapp.apk
```

Reinstall over an existing copy and keep its data:

```
adb install -r myapp.apk
```

Find an app's package name, then remove it:

```
adb shell pm list packages firefox
adb shell pm uninstall org.mozilla.firefox
```

Add `-k` before the package name to keep the app's data and cache.

## Copy files

```
adb push notes.txt /sdcard/Download/notes.txt
adb pull /sdcard/DCIM/Camera/photo.jpg .
```

`push` sends to the phone, `pull` copies to your computer (the `.` means "this folder").

## Take a screenshot

The method that works everywhere: save on the phone, then pull it over.

```
adb shell screencap /sdcard/screen.png
adb pull /sdcard/screen.png
```

Or in one step, straight to your computer:

```
adb exec-out screencap -p > screen.png
```

On Windows, run the one-step version in **Command Prompt**, not Windows PowerShell 5. That older PowerShell rewrites the image data as it saves it and the file won't open. The two-step version works anywhere.

## Record the screen

```
adb shell screenrecord /sdcard/demo.mp4
```

Press **Ctrl+C** to stop, then `adb pull /sdcard/demo.mp4`. Things to know:

- It stops by itself after **3 minutes**. Use `--time-limit 30` for a shorter clip.
- **Sound isn't recorded.**
- Rotating the phone mid-recording isn't supported and cuts off part of the picture.
- `--size 1280x720` and `--bit-rate 6000000` make smaller files.

Tip: turn on **Show taps** in Developer options first, so viewers can see where you touch.

## Read the system log (logcat)

Android keeps a running log of what apps and the system are doing. It's the first place to look when an app crashes.

```
adb logcat
```

That streams everything, which is a lot. Press **Ctrl+C** to stop. Each line has a priority letter, from least to most important:

`V` Verbose, `D` Debug, `I` Info, `W` Warning, `E` Error, `F` Fatal (and `S` Silent, which hides everything).

Useful variations:

```
adb logcat *:W
adb logcat MyApp:D *:S
adb logcat -d > log.txt
adb logcat -c
```

- `*:W` shows warnings and worse from everything.
- `MyApp:D *:S` shows only the `MyApp` tag at Debug and above, and silences the rest.
- `-d` prints what's in the log now and stops, so `> log.txt` saves it to a file you can share.
- `-c` clears the log, so you can reproduce a problem and see only fresh lines.

In some shells (PowerShell, zsh) the `*` needs quotes: `adb logcat "*:W"`. Run `adb logcat --help` to see every option your phone supports.

## When something goes wrong

- **"adb: command not found" / not recognised:** you're not in the `platform-tools` folder, or (Termux) `android-tools` isn't installed.
- **No devices listed:** check the cable (some are charge-only), USB debugging is on, and you accepted the prompt.
- **"more than one device/emulator":** use `-s <serial>`.
- **Stuck or confused:** `adb kill-server`, then run any adb command to start it fresh.

## Keep it safe

- Only accept the USB debugging prompt on computers you own.
- Turn USB and Wireless debugging off when you're done.
- Developer options has **Revoke USB debugging authorizations** to forget every computer you've approved.

## Sources

These pages were used to check the facts in this article:

- [Android Developers: Android Debug Bridge (adb)](https://developer.android.com/tools/adb) (connecting, pairing, install, files, screencap, screenrecord, package manager)
- [Android Developers: Logcat command-line tool](https://developer.android.com/tools/logcat) (priorities, filters, output)
- [Android Developers: SDK Platform Tools release notes](https://developer.android.com/tools/releases/platform-tools) (download)

## Further reading

- [Developer options worth knowing](developer-options-worth-knowing.html)
- [Viewing app folders on newer Android without root](android-app-data-without-root.html) (uses `adb pull` on Android/data)
- [What Shizuku is and why apps use it]({{ '/shizuku/what-is-shizuku.html' | relative_url }})
