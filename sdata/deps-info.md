This file contains information about the dependencies.

It mainly describes about `sdata/dist-arch` which is actively maintained by the devs.

Tips:
- The packages which name has prefix `catalyst-` are defined with local files `PKGBUILD`. There're two types:
  - **Meta packages**, which do not have actual content but only include other packages specified in the array `depends`.
  - **Actual packages**, which not only install dependencies listed in `depends`, but also build packages which have actual content to be installed later.
- For each package included in the local `PKGBUILD`s which name does **not** have prefix `catalyst-`, for example `rsync`, it's either from [Arch Linux Packages](https://archlinux.org/packages) or vendored under `sdata/dist-arch/vendored/` (a local copy of a package that is not in the official repos). Search the package name on Arch Linux Packages, or read the vendored `PKGBUILD`, to get the info (e.g. what executable(s) the package provides).

# Meta packages
## catalyst-apps
The fixed apps that keybinds and the shell launch. Change them in `~/.config/hypr/custom/variables.lua`.
- `firefox`
  - Browser.
- `vim`
  - Text editor.
- `libreoffice-fresh`
  - Office suite.
- `btop`
  - Task manager.

## catalyst-audio
- `cava`
  - Used in Quickshell config.
- `pavucontrol-qt`
  - Used in Hyprland and Quickshell config.
- `wireplumber`
  - Not explicitly used.
- `pipewire-pulse`
  - Not explicitly used.
- `playerctl`
  - Used in Hyprland and Quickshell config.
- `easyeffects`
  - Used in Quickshell config (EasyEffects toggle).
- `pipewire`
  - Provides `pw-play`, used by Quickshell to play system sounds.

## catalyst-backlight
- `brightnessctl`
  - Used in Hyprland and Quickshell config.
- `ddcutil`
  - Used in Quickshell config.

## catalyst-basic
- `coreutils`
  - Too many executables involved, not sure where been used.
- `cliphist`
  - Used in Hyprland and Quickshell config.
- `jq`
  - Widely used.
- `xdg-user-dirs`
  - Used in Hyprland and Quickshell config.
- `xdg-utils`
  - Provides `xdg-open`, used in Quickshell config.
- `libnotify`
  - Provides `notify-send`, used in Hyprland and Quickshell scripts.
- `rsync`
  - Used in install script.

## catalyst-fonts-themes
- `adw-gtk-theme`
  - [source](https://github.com/lassekongo83/adw-gtk3)
  - Used in Quickshell config.
- `breeze`
  - Used in kdeglobals config.
- `breeze-plus` (vendored)
  - [source](https://github.com/mjkim0727/breeze-plus)
  - Used in kde-material-you-colors config.
- `darkly-bin` (vendored)
  - `darkly` is supposed to be set as the theme for Qt apps, just have not figured out how to properly set it yet.
- `fontconfig`
  - Basic component which is nearly a must.
- `otf-space-grotesk` (vendored)
  - [source](https://github.com/floriankarsten/space-grotesk)
  - Used in Quickshell and matugen config.
- `ttf-jetbrains-mono-nerd`
  - Font name: `JetBrains Mono NF`, `JetBrainsMono Nerd Font`.
  - Used in kdeglobals, kitty, qt5ct, qt6ct and Quickshell config.
- `ttf-material-symbols-variable`
  - Font name: `Material Symbols Rounded`, `Material Symbols Outlined`
  - Used in Hyprland, matugen and Quickshell config.
- `ttf-readex-pro` (vendored)
  - Font name: `Readex Pro`
  - Used in Quickshell config.
- `ttf-twemoji` (vendored)
  - Not explicitly used, but it may help as fallback for displaying emoji characters.

## catalyst-hyprland
- `hyprland`
  - Surely needed.
- `hyprsunset`
  - Used in Quickshell config.
- `wl-clipboard`
  - Surely needed.

## catalyst-kde
- `bluedevil`
  - Provides `kcmshell6 kcm_bluetooth` used by Quickshell bluetooth functionality.
- `dolphin`
  - Used in Hyprland and Quickshell config.

## catalyst-portal
- `xdg-desktop-portal`
  - Basic component.
- `xdg-desktop-portal-kde`
  - Basic component.
- `xdg-desktop-portal-gtk`
  - Basic component.
- `xdg-desktop-portal-hyprland`
  - Basic component.

## catalyst-python
The shell's Python scripts run with `/usr/bin/python3`; there is no venv.
- `python-numpy`, `python-pillow`
  - Used in `scripts/images/least_busy_region.py` and `scripts/colors/scheme_for_image.py`; Pillow also in `scripts/colors/generate_colors_material.py`.
  - Also dependencies of `kde-material-you-colors`.
- `python-materialyoucolor` (vendored)
  - Used in `scripts/colors/generate_colors_material.py`.
- `kde-material-you-colors` (vendored)
  - Used by the matugen KDE wrapper to theme Qt apps.

## catalyst-screencapture
- `grim`
  - Used in Hyprland and Quickshell config for screenshots.
- `slurp`
  - Used in Hyprland and Quickshell config.
- `swappy`
  - Used in Quickshell config.
- `tesseract`
  - Used in Quickshell and Hyprland config.
- `tesseract-data-eng`
  - Used as data for tesseract.
- `wf-recorder`
  - Used in Quickshell config.

## catalyst-toolkit
- `kitty`
  - The terminal. Used in Hyprland, kdeglobals and Quickshell config; kitty config is also included as dots.
- `gnome-keyring`
  - Provides `gnome-keyring-daemon`, used in Hyprland and Quickshell config.
- `networkmanager`
  - Basic component. Quickshell's network service uses `nmcli`.
- `nm-connection-editor`
  - Opened by the Quickshell network settings buttons.
- `upower`
  - Used in Quickshell config.
- `ydotool`
  - Used in Quickshell config to press Ctrl+V when pasting clipboard history entries.

## catalyst-widgets
- `matugen`
  - Used in Quickshell.
- `glib2`
  - Provides executable `gsettings`
  - Used in install script, also in matugen and quickshell config.
- `imagemagick`
  - Provides executable: `magick`
  - Used in Quickshell config and `scripts/thumbnails/thumbgen.sh` (wallpaper selector thumbnails).
- `hypridle`
  - Used for loginctl to lock session.
- `hyprlock`
  - Installed as fallback; its config is also included.
- `hyprpicker`
  - Used in Hyprland and Quickshell config.
- `libqalculate`
  - Used in Quickshell config, providing math ability in searchbar.
  - Note that `qalc` is the needed executable, provided by [libqalculate](https://archlinux.org/packages/extra/x86_64/libqalculate).
- `mpvpaper` (vendored)
  - [source](https://github.com/GhostNaN/mpvpaper)
  - Plays video wallpapers.
- `ffmpeg`
  - Grabs the first frame of a video wallpaper: `scripts/colors/switchwall.sh` uses it for colors,
    `scripts/thumbnails/thumbgen.sh` for the wallpaper selector's thumbnail (and for AVIF images
    when ImageMagick has no libheif).

# Actual packages
## catalyst-quickshell
- `quickshell`
  - The official Arch package (0.3.2 when this was written).
- Extra dependencies (mainly Qt things) needed by the catalyst Quickshell config:
  `qt6-5compat`, `qt6-avif-image-plugin` (vendored), `qt6-imageformats`, `qt6-svg`,
  `qt6-wayland`, `kirigami`, `kdialog`

## catalyst-bibata-modern-classic-bin
- [source](https://github.com/ful1e5/Bibata_Cursor)
- Used in Hyprland config, not necessary.
