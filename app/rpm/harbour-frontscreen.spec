Name:       harbour-frontscreen
Version:    0.5
Release:    1
Summary:    Style and animations for the front screen
License:    MIT
BuildArch:  noarch
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   libsailfishapp-launcher

%description
QML-only Sailfish OS app, launched by sailfish-qml: C64-style front
screens for the Commodore Callback 8020, and the page that picks one.

%install
mkdir -p %{buildroot}%{_datadir}/%{name} %{buildroot}%{_datadir}/applications
cp -r %{_srcdir}/qml %{buildroot}%{_datadir}/%{name}/
cp %{_srcdir}/%{name}.desktop %{buildroot}%{_datadir}/applications/
for s in 86 108 128 172; do
  mkdir -p %{buildroot}%{_datadir}/icons/hicolor/${s}x${s}/apps
  cp %{_srcdir}/icons/${s}x${s}/%{name}.png %{buildroot}%{_datadir}/icons/hicolor/${s}x${s}/apps/
done

# On uninstall (not on an update), give back the phone's own front screen if
# this one is in use; otherwise the setting would point at a missing file. It's
# a user setting, so it's changed as each user who is signed in.
%preun
if [ "$1" = 0 ]; then
  for run in /run/user/*; do
    bus="$run/dbus/user_bus_socket"
    [ -S "$bus" ] || continue
    su -s /bin/sh "$(stat -c %U "$run")" -c '
      export DBUS_SESSION_BUS_ADDRESS="unix:path='"$bus"'"
      key=/desktop/lipstick-jolla-home/aux_display_view
      case "$(dconf read $key)" in */harbour-frontscreen/*) dconf reset $key ;; esac' </dev/null || :
  done
fi
:

%files
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
