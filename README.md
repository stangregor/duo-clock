# DuoClock

An iPhone-style **Liquid Glass clock** as a live wallpaper on **every screen** of your Mac.

![DuoClock in daylight](docs/day.jpg)

*Shown with the iPhone desert wallpaper, which is Apple's and is not included. The repo ships with a simple placeholder desert; use any picture you like.*

| Night |
|---|
| ![DuoClock at night](docs/night-closeup.jpg) |

## What it does

- Big, condensed digits made of frosted glass: the wallpaper bends inside them like a lens, with a soft bright rim and a hairline edge.
- The date sits above, and the clock rests just above a point you choose in the picture (a ridge, the horizon).
- Light picture by day, dark picture at night, following macOS Light/Dark (Automatic works).
- One window per display, below your desktop icons, click-through, on every Space. Reacts to screens being plugged in or out.
- Redraws once a minute: no measurable CPU when idle.

## How it works

1. `web/index.html` is the whole look: background picture, clock, glass effect (HTML, CSS and SVG filters).
2. `DuoClock.swift` is a tiny AppKit app (~100 lines) that opens a borderless window at desktop level on each screen and shows that page in a WebKit view.
3. A LaunchAgent starts it at login.

## Install

Needs macOS 13 or later and the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/stangregor/duo-clock.git
cd duo-clock
./install.sh
```

This builds `~/Applications/DuoClock.app`, copies the page to `~/Library/Application Support/DuoClock/web/`, and starts it now and at every login. Nothing is downloaded and nothing needs admin rights.

## Use your own picture

1. Put two pictures of the same size in `~/Library/Application Support/DuoClock/web/wallpaper/`: `light.png` for day and `dark.png` for night.
2. Open `index.html` there and edit `CONFIG` at the top of the script:
   - `width` and `height`: the pictures' size in pixels.
   - `peak`: how far down the picture the clock should rest (0 = top, 1 = bottom).
   - `ridge`: where that point lands on the screen (0 = top, 1 = bottom).
3. Reload: `launchctl kickstart -k gui/$(id -u)/com.duoclock.agent`

To change the look, edit `web/index.html` in this repo and run `./reload.sh`.

## Uninstall

```bash
./uninstall.sh        # keeps your pictures
./uninstall.sh --all  # removes everything
```

## Notes

- Your normal macOS wallpaper stays set underneath; DuoClock simply covers it.
- The clock uses the system font. It's 24-hour, with no leading zero (8:20).
- Log: `~/Library/Logs/DuoClock.log`.

## Licence

MIT. Wallpapers and fonts you add are under their own licences.
