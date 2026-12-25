#!/bin/sh
# Runs the whole front screen with stand-ins for the phone's modules, and checks
# privacy, the low battery rule, alarms and what comes before what. Needs the
# callback-render image (see feed.sh).
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp screen/*.qml screen/*.js "$tmp/"; chmod 755 "$tmp"
# The stand-ins can't have properties that start with a capital.
sed -i 's/DBus.SystemBus/DBus.systemBus/; s/Mpris.Playing/Mpris.playing/; s/BatteryStatus.Connected/1/g; s/WallClock.Minute/1/' "$tmp"/*.qml
out=$(timeout 30 docker run --rm -e HOME=/tmp -e QT_FORCE_STDERR_LOGGING=1 -e QT_QPA_PLATFORM=offscreen -e QT_QUICK_BACKEND=software \
  -v "$PWD/tests":/t:ro -v "$tmp":/q:ro callback-render /usr/lib64/qt5/bin/qmlscene -I /t/feed/mods -I /t/music/mods -I /t/phone/mods /t/phone/phone.qml 2>&1 | grep -v XDG)
echo "$out"
echo "$out" | grep -qE 'Error|NOT OK' && exit 1
[ "$(echo "$out" | grep -c ' ok ')" = 47 ] && echo "phone: pass"
