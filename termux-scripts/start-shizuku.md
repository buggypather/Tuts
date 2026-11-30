---
title: "How to start Shizuku when Wireless debugging is active"
parent: Termux
nav_order: 6
---

# How to Start Shizuku Immediately When Wireless Debugging Is Active

A Termux bash script that waits for Wireless debugging to turn on, then starts Shizuku for you. No root and no computer needed.

**Download:** [start-shizuku.sh](downloads/start-shizuku.sh)

## What you need

Android 11 or later, the Shizuku app, and Termux (the F-Droid or GitHub build). Termux:Boot is optional, for running the script after a reboot.

## One-time setup

1. Install the tools in Termux: `pkg install android-tools nmap`
2. Turn on Developer options (tap Build number 7 times in About phone), then turn on Wireless debugging.
3. Pair Termux: open Wireless debugging > Pair device with pairing code. With Termux in split screen, run `adb pair 127.0.0.1:<port> <code>` using the port and code shown.
4. Open the Shizuku app once so it unpacks its start script.
5. Save the script below as `~/start-shizuku.sh` and make it runnable: `chmod +x ~/start-shizuku.sh`

## Everyday use

1. Turn on Wireless debugging. Tip: add the Wireless debugging tile from Developer options > Quick settings developer tiles, so it is one tap away.
2. Run `~/start-shizuku.sh` in Termux.
3. Optional: run `~/start-shizuku.sh --off` to turn Wireless debugging off again once Shizuku is running.

## Run it automatically after a reboot (optional)

Install the Termux:Boot app and open it once. Then create a startup file:

```
mkdir -p ~/.termux/boot
printf '#!/data/data/com.termux/files/usr/bin/sh\ntermux-wake-lock\n~/start-shizuku.sh\n' > ~/.termux/boot/start-shizuku
chmod +x ~/.termux/boot/start-shizuku
```

After each reboot, the script waits up to 5 minutes for you to tap Wireless debugging on, then starts Shizuku.

## How it works

1. Looks for the Wireless debugging port with adb's mDNS discovery, and falls back to scanning ports 30000 to 49999 with nmap.
2. Connects Termux to the phone through local adb.
3. Runs Shizuku's own start.sh (Shizuku 11.2.0 and later), or the starter inside the app if that file is missing.
4. Checks that the shizuku_server process is running and tells you the result.

## Troubleshooting

1. "Gave up after 300s": Wireless debugging was not on, or the phone was not on Wi-Fi.
2. "Found port ... but couldn't connect": Termux is not paired yet. Do setup step 3 again.
3. "Shizuku didn't start": open the Shizuku app once, then run the script again.

## The script

{% raw %}
```bash
#!/data/data/com.termux/files/usr/bin/bash
# start-shizuku.sh: wait for Wireless debugging, then start Shizuku over local adb.
# One-time setup in Termux:
#   pkg install android-tools nmap
#   adb pair 127.0.0.1:<pairing port> <pairing code>   (Wireless debugging > Pair device with pairing code)
# Usage: start-shizuku.sh [--off]   (--off turns Wireless debugging off again afterwards)

PKG=moe.shizuku.privileged.api
TIMEOUT=300   # seconds to keep waiting for Wireless debugging

find_port() {
  # 1) Ask adb's mDNS discovery for the Wireless debugging connect port
  local p
  p=$(adb mdns services 2>/dev/null | grep -m1 '_adb-tls-connect' | grep -oE ':[0-9]{4,5}' | tr -d ':')
  if [ -n "$p" ]; then echo "$p"; return 0; fi
  # 2) Fall back to scanning the range Android picks connect ports from
  for p in $(nmap -p 30000-49999 --open -T4 127.0.0.1 2>/dev/null | grep -oE '^[0-9]+/tcp' | cut -d/ -f1); do
    if adb connect "127.0.0.1:$p" 2>/dev/null | grep -q 'connected to'; then echo "$p"; return 0; fi
  done
  return 1
}

shizuku_running() {
  adb -s "$DEV" shell pidof shizuku_server >/dev/null 2>&1
}

echo "Waiting for Wireless debugging..."
waited=0
until PORT=$(find_port); do
  sleep 5; waited=$((waited + 5))
  if [ "$waited" -ge "$TIMEOUT" ]; then echo "Gave up after ${TIMEOUT}s. Is Wireless debugging on?"; exit 1; fi
done

DEV="127.0.0.1:$PORT"
adb connect "$DEV" >/dev/null 2>&1
if ! adb -s "$DEV" get-state >/dev/null 2>&1; then
  echo "Found port $PORT but couldn't connect. Pair Termux first (see the top of this script)."; exit 1
fi
echo "Connected on $DEV"

if shizuku_running; then
  echo "Shizuku is already running."
else
  # Official start script (Shizuku 11.2.0 and later)
  adb -s "$DEV" shell sh /storage/emulated/0/Android/data/$PKG/start.sh
  # Fallback: run the starter binary from the installed app if start.sh wasn't there
  if ! shizuku_running; then
    APKDIR=$(adb -s "$DEV" shell pm path $PKG | head -n1 | sed 's/^package://; s#/base.apk##' | tr -d '\r')
    STARTER=$(adb -s "$DEV" shell "ls $APKDIR/lib/*/libshizuku.so 2>/dev/null" | head -n1 | tr -d '\r')
    [ -n "$STARTER" ] && adb -s "$DEV" shell "$STARTER"
  fi
  sleep 2
  if shizuku_running; then echo "Shizuku started."; else echo "Shizuku didn't start. Open the Shizuku app once, then try again."; exit 1; fi
fi

if [ "$1" = "--off" ]; then
  adb -s "$DEV" shell settings put global adb_wifi_enabled 0
  echo "Wireless debugging turned off."
fi
```
{% endraw %}
