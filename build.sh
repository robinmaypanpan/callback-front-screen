#!/bin/sh
# Builds the app into dist/noarch/ as an RPM. Needs only Docker.
set -e
cd "$(dirname "$0")"
rm -rf app/qml/screens
cp -r screen app/qml/screens
mkdir -p dist
docker run --rm -v "$PWD":/work:Z -w /work fedora:40 sh -c '
  dnf -y -q install rpm-build >/dev/null &&
  rpmbuild -bb app/rpm/harbour-frontscreen.spec \
    --define "_srcdir /work/app" --define "_rpmdir /work/dist" \
    --define "_binary_payload w9.gzdio" --define "__os_install_post %{nil}" &&
  chown -R '"$(id -u):$(id -g)"' /work/dist'
ls dist/noarch/*.rpm
