---
title: "Developer options worth knowing"
parent: Android
nav_order: 3
---

# Developer options worth knowing

Every Android phone has a hidden settings menu called **Developer options**. It's meant for app builders, but a handful of its switches are useful to anyone: wireless debugging, handy Quick Settings tiles, and a way to make your phone feel faster.

This guide covers how to turn the menu on and the few settings worth knowing about. You don't need root, and nothing here changes your phone permanently.

## Turn on Developer options

1. Open **Settings** and find **Build number**. Where it lives depends on the phone:
   - **Google Pixel:** Settings > About phone > Build number
   - **Samsung Galaxy:** Settings > About phone > Software information > Build number
   - **OnePlus:** Settings > About phone > Build number
2. Tap **Build number** seven times. You may be asked for your PIN. When you see **"You are now a developer!"**, you're done.
3. Go back. **Developer options** now appears in Settings, usually under **Settings > System** or at the bottom of the main Settings list.

At the top of the Developer options screen there's a main switch. While it's off, most of the options below are switched off too. If you want everything back to normal, turn that switch off.

## Wireless debugging

Wireless debugging (Android 11 and later) lets a computer, or an app like Termux on the same phone, talk to your phone over Wi-Fi using ADB. It's what tools such as Shizuku use to start without a cable.

1. Connect to Wi-Fi.
2. In Developer options, turn on **Wireless debugging** and allow it on your network.
3. To link a new device, tap **Wireless debugging** (the words, not the switch), then **Pair device with pairing code** (some phones say *Pair using pairing code*). You'll see an IP address, a port and a six-digit code to type into the other device.

Things to know:

- It turns itself off when you leave Wi-Fi or switch networks, and often after a reboot.
- The port number changes each time it's turned on.
- Paired computers stay listed under **Paired devices**. Tap one and choose **Forget** to remove it.

The [ADB basics](adb-basics.html) article shows what to do once you're connected.

## USB debugging

**USB debugging** does the same job over a cable. The first time you plug into a computer, the phone asks whether to trust that computer's key. Only say yes to computers you own.

If you've ever plugged into a shared or public computer, **Revoke USB debugging authorizations** removes every computer you've approved, so each one has to ask again.

## Quick settings developer tiles

**Quick settings developer tiles** adds some developer switches to the Quick Settings panel you pull down from the top of the screen, so you don't have to dig through menus.

1. In Developer options, tap **Quick settings developer tiles** and turn on the tiles you want.
2. Pull down Quick Settings, tap the pencil (edit) icon, and drag the new tiles into place.
3. Tap the pencil again to finish.

The list differs between phones and Android versions. Common ones include **Show layout bounds** and **Force RTL layout**, and on Android 11 and later, **Wireless debugging**. The Wireless debugging tile is the one most people want: one tap turns it on, and on most phones a long-press opens the Wireless debugging screen.

## Animation scales: make your phone feel faster

Under the **Drawing** heading are three settings:

- **Window animation scale:** windows opening and closing.
- **Transition animation scale:** moving between screens.
- **Animator duration scale:** animations inside apps.

Each is set to **1x** by default. A lower number means faster animations. Setting all three to **0.5x** makes the phone feel snappier without looking odd. **Animation off** removes them entirely. App testers turn all three off before running automated UI tests (Espresso), because animations can make those tests unreliable.

None of this makes the phone itself faster; you just spend less time watching animations.

## Other useful switches

- **Stay awake:** keeps the screen on while the phone is charging. Handy when you're following a guide or running something long in Termux.
- **Show taps:** draws a circle where your finger touches the screen. Great for screen recordings and tutorials.
- **Pointer location:** shows cross-hairs and the exact screen coordinates of your touch.
- **Select mock location app:** lets a GPS-faking app set your location, for testing how an app behaves elsewhere.

## For app builders (switch these back off)

These are for testing your own apps. They make everyday use worse, so turn them off when you're done:

- **Don't keep activities:** closes every screen of an app as soon as you leave it. It's a quick way to check that your app saves and restores its state properly.
- **Background process limit:** limits how many apps can stay running in the background at once.
- **Show layout bounds:** outlines every view on screen, to check spacing and alignment.

## A word of caution

Developer options aren't dangerous, but a few things are worth remembering:

- Change one setting at a time, so you know what to undo if something feels off.
- Leave settings you don't recognise alone.
- Turn **USB debugging** and **Wireless debugging** off when you're not using them. Anyone who's paired can reach your phone over ADB.
- Some banking and payment apps refuse to run while Developer options or debugging is on. Turning the main switch off usually fixes it.

## Sources

These pages were used to check the facts in this article:

- [Android Developers: Configure on-device developer options](https://developer.android.com/studio/debug/dev-options)
- [Android Developers: Android Debug Bridge (adb)](https://developer.android.com/tools/adb) (Wireless debugging and pairing)
- [Android Developers: Espresso setup instructions](https://developer.android.com/training/testing/espresso/setup) (the three animation settings)
- [How-To Geek: Every Android developer option explained](https://www.howtogeek.com/every-android-developer-option-explained/) (Quick Settings tiles, animation scales, revoking USB authorizations)

## Further reading

- [ADB basics](adb-basics.html)
- [What Shizuku is and why apps use it]({{ '/shizuku/what-is-shizuku.html' | relative_url }})
