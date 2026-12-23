# Callback Front Screen

Front screens for the Commodore Callback 8020, in three collections, and an app on the phone to choose between them. The clock, your newest notification, what is playing and incoming calls.

| 8020: Side stripes | C64: Classic C64 | Y2K: Fresh air |
|---|---|---|
| <img src="docs/gallery/side-stripes/clock.png" width="200" alt="Side stripes: clock"> | <img src="docs/gallery/classic-c64/clock.gif" width="200" alt="Classic C64: clock"> | <img src="docs/gallery/fresh-air/clock.gif" width="200" alt="Fresh air: clock"> |
| <img src="docs/gallery/side-stripes/message.png" width="200" alt="Side stripes: a message"> | <img src="docs/gallery/classic-c64/message.gif" width="200" alt="Classic C64: a message"> | <img src="docs/gallery/fresh-air/message.png" width="200" alt="Fresh air: a message"> |

- Eighteen styles in three collections. **[See them all](docs/gallery.md)**
  - **8020:** Rainbow, Side stripes and See-through, made to match the phone
  - **C64:** Classic C64, Raster bars, Maze, Start-up, Disk directory, Text adventure, High scores and Desktop
  - **Y2K:** Family PC, Disc player, Camcorder, Fresh air, Sunrise, Night train and Radar rings
- Your newest notifications show up on the front screen.
- Music, podcasts and other audio: the cover, title and artist, drawn to suit each style.
- Alarms and timers light up the front screen until you stop them
- A charging screen while the phone is plugged in, and a warning at 15% battery
- Incoming calls fill the screen, each style in its own way
- Go back to Commodore's original screen at any time

I made this to be very simple: A single native Sailfish app with no extra helpers or PC programs or anything.

**[Download the latest version](https://github.com/robinmaypanpan/callback-front-screen/releases/latest)** of the Front Screen app for the phone

## See it in action

| Rainbow | Classic C64 | Maze |
|---|---|---|
| ![Rainbow: clock, a message, then a newer one](docs/rainbow.gif) | ![Classic C64: clock, a message, then a call](docs/blue.gif) | ![Maze: clock, then a message, while the maze draws itself](docs/maze.gif) |

While audio is playing:

![Rainbow, Classic C64, Text adventure and Desktop, each with a cover, a title and an artist](docs/playing.png)

When an alarm goes off:

![Raster bars, Classic C64, Rainbow and High scores with an alarm going off](docs/alarms.gif)

While charging:

![Maze, Raster bars, Rainbow and Text adventure while charging, each with its own moving battery level](docs/charging.gif)

**[See all eighteen styles in the gallery](docs/gallery.md)**

On Rainbow, Classic C64, Start-up and Disk directory, the default call animation is **Tape loading**: [see it here](docs/tape-loading.gif). **It flashes quickly**, about 12 times a second. If flashing lights are a problem for you or people near you, choose Rolling bars or Still.

## Read this first

**Use this at your own risk.** This is an unofficial app, provided as is, with no warranty of any kind. You are responsible for what you do with your phone.
- **It could stop working at any time.** It depends on how the phone's software works today, and Commodore or Jolla can change that without notice.
- **People near you can read your messages.** The front screen shows who a message is from and what it says. Under **Notifications** you can choose **Sender only** or **No details**. In the phone's privacy mode it only says "New text" or "New alert". They can also see what you are playing; you can turn that off.

## Install it

1. On the phone, open **Settings > Untrusted software** and allow it. This lets you install apps from outside the store.
2. Get the `.rpm` file into the phone's **Downloads**. By USB: plug the phone into a PC and copy the file to **Downloads**.
3. Open the file in the phone's file manager and install it.
4. Find **Front Screen** in your apps and open it. The front screen does not change until you pick a style and press **Save**.

Developer mode and SSH are not needed.

### I tried to install it and it's not working

If nothing happens when you open the file, or it won't install, try these in order:

1. **Check whether it is already installed.** Installing does not open the app or change the front screen. Look for **Front Screen** in your apps, open it, pick a style and press **Save**.
2. **Allow untrusted software.** Open **Settings**, go to the **System** tab, and scroll down to **Security**. Open **Untrusted software** and turn on **Allow untrusted software**. The dot beside it lights up when it is on.

   | Settings > System > Untrusted software | Turned on |
   |---|---|
   | <img src="docs/untrusted-1.jpg" width="240" alt="The System tab of Settings, with Untrusted software selected under Security"> | <img src="docs/untrusted-2.jpg" width="240" alt="The Untrusted software page, with Allow untrusted software turned on"> |

3. **Update the phone.** On the same **System** tab, scroll further down to **Sailfish OS updates** and open it. Press **Options** and choose **Check for update**. If there is one, install it. When the page says **Up to date**, you have the latest version. Front Screen is only tested on the latest version.

   | Settings > System > Sailfish OS updates | Up to date |
   |---|---|
   | <img src="docs/update-1.jpg" width="240" alt="The System tab of Settings, with Sailfish OS updates selected"> | <img src="docs/update-2.jpg" width="240" alt="The Sailfish OS updates page, saying Up to date, version 5.3.0.27"> |

4. **Restart the phone.** Once it is back on, wait 30 seconds so that everything can finish starting up. Then open the file again.

## Use it

1. Open **Front Screen**.
2. Press up and down to pick a setting, and left or right to change it. **Collection** picks the group of styles, and **Style** the one in it. Only the previews change.
3. Press **Save**, the right soft key.
4. Close the phone and press the side button to look.

To remove the app, uninstall it as usual. If one of its screens is in use, the phone goes back to Commodore's original.

To update, install the newer file over the old one. Your settings are kept. If you are updating from version 0.5 or earlier and the front screen does not change, restart the phone once.

## What it does to the phone

While you use it, it does not use root or change any system files. It changes one user setting, so that the phone shows this app's screen instead of its own:

    /desktop/lipstick-jolla-home/aux_display_view

Your choices, and which notifications you have already seen, are kept under `/apps/callbackapps/frontscreen/`. That list holds numbers and times, never what a message says. The app does not use the internet. It shows a cover only if the app that is playing has one stored on the phone.

It also adds one small sandbox rule, `/etc/sailjail/permissions/harbour-frontscreen.profile`. It lets the app read the folder with the phone's own front screen, so that it can preview it. Uninstalling removes the rule.

The animations only run while the front screen is lit or a call is ringing, to spare the battery.

Uninstalling puts that setting back. If the front screen is ever blank, install the app again, set Collection to **Default** and save. Or, with developer mode on, log in over SSH as `defaultuser` and run:

    dconf reset /desktop/lipstick-jolla-home/aux_display_view

## Make your own style

Each style is one small QML file in [`screen/`](screen), 128 by 160 pixels. `StyleBadge.qml` is Rainbow, and is a good one to start from. `Panel.qml` lists what a style can show, `AuxDisplay.qml` fills it in from the phone, `TextFeed.qml` reads the notifications, `Player.qml` reads what is playing, `Ringer.qml` notices alarms, and `when.js` writes the clock and date. Its playing screen is a second file, such as `PlayBadge.qml`, its charging and low battery screen a third, such as `ChargeBadge.qml`, and its alarm screen a fourth, such as `AlarmBadge.qml`. The newer styles are drawn by one JavaScript file each instead, such as `disc.js`, which `Drawn.qml` and `Sketch.qml` run for every screen. Add a new style's name to `AuxDisplay.qml`, and to the collections in `app/qml/pages/FrontPage.qml`.

## Build

    ./build.sh

It needs only Docker. The app lands in `dist/noarch/`.

To make a release: raise the version in `app/rpm/harbour-frontscreen.spec`, build, put the `.rpm` in `download/` as `fs-<version>.rpm`, write `docs/releases/<version>.md`, and push a tag such as `v0.6`. GitHub makes the release.

## Thanks

This began with [Callback Front Screen Editor](https://github.com/darkuni/Callback-Front-Screen-Editor) by darkuni, which showed how the front screen can be changed without root. Use that one if you want your own picture behind the clock. None of its code is used here.

The idea for the alarm screen came from [Lights](https://github.com/hozemigel/callback-lights) by hozemigel, which also showed how to notice an alarm. Try it if you want colored lights for each app and person.

## License

[MIT](LICENSE). The C64 style lettering is made from [Sixtyfour](https://github.com/jenskutilek/homecomputer-fonts) by Jens Kutilek, under the [SIL Open Font License](screen/Sixtyfour-OFL.txt).

Commodore's and Jolla's own screen files are proprietary and are not included here. The Rainbow style uses a font that is already on the phone.

This is an unofficial project. It is not made or endorsed by Commodore or Jolla.
