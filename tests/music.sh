#!/bin/sh
# Loads Player.qml with a stand-in for the phone's music interface and checks
# what it makes of a few tracks. Needs the callback-render image (see feed.sh).
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# The stand-in can't have a property that starts with a capital.
sed 's/Mpris.Playing/Mpris.playing/' screen/Player.qml > "$tmp/Player.qml"; chmod 755 "$tmp"
out=$(timeout 30 docker run --rm -e HOME=/tmp -e QT_FORCE_STDERR_LOGGING=1 -e QT_QPA_PLATFORM=offscreen -e QT_QUICK_BACKEND=software \
  -v "$PWD/tests/music":/t:ro -v "$tmp":/q:ro callback-render /usr/lib64/qt5/bin/qmlscene -I /t/mods /t/music.qml 2>&1 | grep -v XDG)
echo "$out"
echo "$out" | grep -qE 'Error|NOT OK' && exit 1
[ "$(echo "$out" | grep -c ' ok ')" = 6 ] && echo "music: pass"
