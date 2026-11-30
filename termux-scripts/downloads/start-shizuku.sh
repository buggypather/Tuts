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
