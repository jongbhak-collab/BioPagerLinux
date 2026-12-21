<img src="assets/BioPagerLinux-icon.svg" width="96" alt="BioPagerLinux icon">

# BioPagerLinux

See your Linux desktops at a glance, with live previews of your apps, in the KDE Plasma panel.

The Linux companion to [BioPager for Windows](https://github.com/jongbhak-collab/BioPager). It is a separate, native Plasma widget written in QML, not a port of the Windows code.

[![Download BioPagerLinux](https://img.shields.io/badge/Download_BioPagerLinux-Linux_Setup-00a651?style=for-the-badge)](https://github.com/jongbhak-collab/BioPagerLinux/releases/latest/download/BioPagerLinux-Setup.sh)

**Latest version: 1.1 · KDE Plasma 6 · Wayland**

[Widget file](https://github.com/jongbhak-collab/BioPagerLinux/releases/latest/download/BioPagerLinux.plasmoid) · [Release details](https://github.com/jongbhak-collab/BioPagerLinux/releases/latest) · [Checksums](https://github.com/jongbhak-collab/BioPagerLinux/releases/latest/download/SHA256SUMS.txt)

## Install or update

Open a terminal, paste this line, and press Enter:

```sh
curl -fsSL https://github.com/jongbhak-collab/BioPagerLinux/releases/latest/download/BioPagerLinux-Setup.sh | sh
```

That is all. BioPagerLinux appears in your panel. No root access is needed.

Or [download the setup file](https://github.com/jongbhak-collab/BioPagerLinux/releases/latest/download/BioPagerLinux-Setup.sh) and run `sh BioPagerLinux-Setup.sh` in the folder where you saved it.

To update, run the same line again, then log out and back in. To remove BioPagerLinux, run `sh BioPagerLinux-Setup.sh --uninstall`.

## Features

- One dark tile per virtual desktop, in a single row. The current desktop is blue.
- Live, scaled-down contents of every window, including windows on other desktops.
- Smooth previews: windows are drawn large, then averaged down.
- The app icon sits in the top-left corner of each window.
- **Click a tile** to switch to that desktop.
- **Scroll the mouse wheel** over the pager to go to the previous or next desktop.

## Recommended setup

Create your desktops in **System Settings > Virtual Desktops** (for example, eight in one row).

To switch instantly, without the sliding animation, turn off **Slide** in **System Settings > Desktop Effects**.

## Requirements

- KDE Plasma 6 on Wayland. Developed on Plasma 6.6.7 with Kubuntu 26.04.
- PipeWire and the KPipeWire QML module (`qml6-module-org-kde-pipewire` on Debian and Ubuntu).

Without a preview stream, a window is shown as a grey box with its icon.

## Known limits

- Minimized windows are not shown.
- Windows cannot be dragged between desktops yet.
- Made for horizontal panels. Vertical panels and multi-monitor setups have not been tested.
- Live previews use some CPU, depending on how much your windows change.

## Build

`sh installer/build.sh` builds the setup file and the widget file into `dist/`. The setup file contains the whole widget and does not download anything.

## Privacy

Previews stay on your computer. The widget saves nothing to disk and uploads nothing. Window contents from other desktops stay visible in the panel, so take care when sharing your screen.

## License

Created by Jong Bhak. [BioLicense 1.0](LICENSE): free for all, including companies and AIs.
