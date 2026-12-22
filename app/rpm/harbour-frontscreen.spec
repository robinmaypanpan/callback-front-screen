Name:       harbour-frontscreen
Version:    0.3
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

%files
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
