# Callback Front Screen

Commodore 64 style front screens for the Commodore Callback 8020, and an app on the phone to choose between them. The clock, your newest notification and incoming calls, in the colors and lettering of a C64.

![The four styles, with the clock on top and a message below](docs/styles.png)

- Four styles: Rainbow, Commodore blue, Start-up and Disk directory
- Your newest notification, with a count of any others. It goes away when you open the phone, like the blue light does, and stays in the phone's own list.
- Incoming calls fill the screen with colored bars, like a C64 loading from tape
- Moving stripes and a blinking cursor, if you want them
- Your choice of 12-hour or 24-hour time, `9:12` or `09:12`, and `22 DEC` or `DEC 22`
- Preview everything before you save it
- Go back to Commodore's original screen at any time

It is one file. There is no PC program, and nothing to connect.

**[Download the latest version](https://github.com/robinmaypanpan/callback-front-screen/releases/latest)** of the Front Screen app for the phone

## See it in action

**The Commodore blue picture below flashes quickly**, about 12 times a second on the phone. It shows **Tape loading**, the default animation for incoming calls ([see it on Rainbow](docs/tape-loading.gif)). If flashing lights are a problem for you or people near you, choose Rolling bars or Still in the app.

| Rainbow | Commodore blue | Start-up and Disk directory |
|---|---|---|
| ![Rainbow: clock, a message, then a newer one](docs/rainbow.gif) | ![Commodore blue: clock, a message, then a call with the tape-loading bars](docs/blue.gif) | ![Start-up, then Disk directory](docs/start-up-and-directory.gif) |

These pictures are drawn on a PC from the app's own files, with colors adjusted to estimate how the phone's screen shows them. The names and messages are made up.

## Read this first

**Use this at your own risk.** This is an unofficial app, provided as is, with no warranty of any kind. You are responsible for what you do with your phone.

- **It is new, and has been tried on one phone**, running Sailfish OS 5.3.0.27.
- **It could stop working at any time.** It depends on how the phone's software works today, and Commodore or Jolla can change that without notice.
- **People near you can read your messages.** The front screen shows who a message is from and what it says. In the phone's privacy mode it only says "New text" or "New alert".

## Install it

1. On the phone, open **Settings > Untrusted software** and allow it. This lets you install apps from outside the store.
2. Get the `.rpm` file into the phone's **Downloads**. By USB: plug the phone into a PC and copy the file to **Downloads**.
3. Open the file in the phone's file manager and install it.

Developer mode and SSH are not needed.

## Use it

1. Open **Front Screen**.
2. Press up and down to pick a setting, and left, right or OK to change it. Only the previews change.
3. Press **Save**, the right soft key.
4. Close the phone and press the side button to look.

| Setting | Choices |
|---|---|
| Style | Rainbow, Commodore blue, Start-up, Disk directory, Commodore's original |
| Incoming calls | Tape loading, Rolling bars, Still |
| Clock | Same as phone, 12-hour, 24-hour |
| Leading zero | Show, Hide |
| Date | 22 DEC, DEC 22 |
| Stripes | Still, Moving |
| Cursor | Blinking, Steady |

To remove the app, uninstall it as usual. If one of its screens is in use, the phone goes back to Commodore's original.

To update, install the newer file over the old one. Your settings are kept. If you are updating from version 0.5 or earlier and the front screen does not change, restart the phone once.

## What it does to the phone

While you use it, it does not use root or change any system files. It changes one user setting, so that the phone shows this app's screen instead of its own:

    /desktop/lipstick-jolla-home/aux_display_view

Your choices, and which notifications you have already seen, are kept under `/apps/callbackapps/frontscreen/`. That list holds numbers and times, never what a message says. The app does not use the internet.

The animations only run while the front screen is lit or a call is ringing, to spare the battery.

Uninstalling puts that setting back. If the front screen is ever blank, install the app again, choose **Commodore's original** and save. Or, with developer mode on, log in over SSH as `defaultuser` and run:

    dconf reset /desktop/lipstick-jolla-home/aux_display_view

## Make your own style

Each style is one small QML file in [`screen/`](screen), 128 by 160 pixels. `StyleBadge.qml` is Rainbow, and is a good one to start from. `Panel.qml` lists what a style can show, `AuxDisplay.qml` fills it in from the phone, `TextFeed.qml` reads the notifications, and `when.js` writes the clock and date. Add a new style's name to `AuxDisplay.qml`, and to the list in `app/qml/pages/FrontPage.qml`.

## Build

    ./build.sh

It needs only Docker. The app lands in `dist/noarch/`.

To make a release: raise the version in `app/rpm/harbour-frontscreen.spec`, build, put the `.rpm` in `download/`, write `docs/releases/<version>.md`, and push a tag such as `v0.6`. GitHub makes the release.

## Thanks

This began with [Callback Front Screen Editor](https://github.com/darkuni/Callback-Front-Screen-Editor) by darkuni, which showed how the front screen can be changed without root. Use that one if you want your own picture behind the clock. None of its code is used here.

## License

[MIT](LICENSE). The C64 style lettering is made from [Sixtyfour](https://github.com/jenskutilek/homecomputer-fonts) by Jens Kutilek, under the [SIL Open Font License](screen/Sixtyfour-OFL.txt).

Commodore's and Jolla's own screen files are proprietary and are not included here. The Rainbow style uses a font that is already on the phone.

This is an unofficial project. It is not made or endorsed by Commodore or Jolla.
