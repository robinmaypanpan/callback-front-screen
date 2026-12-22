#!/bin/sh
# Loads TextFeed.qml with stand-ins for the phone's modules and one waiting
# message, and checks that the message comes through. Needs the callback-render
# Docker image (fedora:40 with qt5-qtdeclarative-devel).
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# The stand-in for DBus can't have a property that starts with a capital.
sed 's/DBus.SystemBus/DBus.systemBus/' screen/TextFeed.qml > "$tmp/TextFeed.qml"; chmod 755 "$tmp"
out=$(timeout 30 docker run --rm -e HOME=/tmp -e QT_FORCE_STDERR_LOGGING=1 -e QT_QPA_PLATFORM=offscreen -e QT_QUICK_BACKEND=software \
  -v "$PWD/tests/feed":/t:ro -v "$tmp":/q:ro callback-render /usr/lib64/qt5/bin/qmlscene -I /t/mods /t/feed.qml 2>&1 | grep -v XDG)
echo "$out"
echo "$out" | grep -q 'Error' && exit 1
echo "$out" | grep -q 'texts 1 Alex | Running late | list \[{"who":"Alex"' && echo "feed: pass"
