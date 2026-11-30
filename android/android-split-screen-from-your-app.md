---
title: "Putting apps into split screen from your own Android app"
parent: Android
nav_order: 2
---

# Putting apps into split screen from your own Android app

Want your app to open another app side by side, or to drop the current app into split screen? You don't need a custom ROM, root, or changes to the system launcher. Android has two public APIs for this, both available since Android 7.0 (API 24).

## What you can and can't do

| You want to... | Possible for a normal app? |
|---|---|
| Open another app next to yours | Yes, with a launch flag |
| Put the current app into split screen | Yes, with an accessibility service |
| Change the recents screen or its split-screen menu | No, that's part of the system launcher (Quickstep) |
| Pair two apps that aren't yours, directly | No, it needs system-only permissions such as `MANAGE_ACTIVITY_TASKS` |

A note for launcher builders: even if your app is the default home screen, recents and gesture navigation stay with the system's Quickstep launcher.

## 1. Open another app next to yours

Launch the other app with `FLAG_ACTIVITY_LAUNCH_ADJACENT`:

```kotlin
val intent = packageManager.getLaunchIntentForPackage("com.example.notes") ?: return
intent.addFlags(Intent.FLAG_ACTIVITY_LAUNCH_ADJACENT or Intent.FLAG_ACTIVITY_NEW_TASK)
startActivity(intent)
```

It opens in the other half of the screen when your app is already in split screen. On some large-screen devices it can start split screen by itself. On most phones, if your app is full screen, it just opens normally.

## 2. Put the current app into split screen

An accessibility service can ask the system to toggle split screen, the same as the user doing it from recents.

**The service class:**

```kotlin
class SplitScreenService : AccessibilityService() {
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {}
    override fun onInterrupt() {}

    fun toggleSplitScreen() {
        performGlobalAction(GLOBAL_ACTION_TOGGLE_SPLIT_SCREEN)
    }
}
```

**Declare it in `AndroidManifest.xml`:**

```xml
<service
    android:name=".SplitScreenService"
    android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE"
    android:exported="false">
    <intent-filter>
        <action android:name="android.accessibilityservice.AccessibilityService" />
    </intent-filter>
    <meta-data
        android:name="android.accessibilityservice"
        android:resource="@xml/split_screen_service" />
</service>
```

**Its settings, in `res/xml/split_screen_service.xml`:**

```xml
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:description="@string/split_screen_service_description"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:notificationTimeout="100" />
```

The description is what users see when they turn the service on, so say plainly what it does.

## 3. Use them together

To pair two apps:

1. Call `toggleSplitScreen()` to put the current app in split screen.
2. Launch the second app with `FLAG_ACTIVITY_LAUNCH_ADJACENT` so it fills the other half.

## Turning the service on

The user has to switch the service on themselves. Your app can't do it for them.

- It appears under **Settings > Accessibility > Downloaded apps** (some phones say Installed apps or Installed services).
- If the app was installed from outside the Play Store on Android 13 or later, the switch may be greyed out. Open the app's **App info** page, tap the three-dot menu, choose **Allow restricted settings**, then go back and turn the service on.
- You can send users straight to the list with `startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))`.

## Before you publish

- **Google Play is strict about accessibility services.** Apps that use them for anything other than helping people with disabilities must explain the use in a prominent disclosure and declare it in the Play Console. Read Google's policy before you submit.
- **Behaviour varies.** Split screen works differently across Android versions and phone makers, so test on real devices.
- **Shizuku won't fill the gaps reliably.** It can reach some hidden APIs, but directly pairing two other apps isn't something to count on.

## Further reading

- [Android Developers: Multi-window support](https://developer.android.com/develop/ui/views/layout/support-multi-window-mode)
- [Android Developers: Create your own accessibility service](https://developer.android.com/guide/topics/ui/accessibility/service)
- [Android Developers: AccessibilityService reference](https://developer.android.com/reference/android/accessibilityservice/AccessibilityService)
