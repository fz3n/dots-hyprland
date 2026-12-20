This file contains information about the dependencies.

It mainly describes about `sdata/dist-arch` which is actively maintained by the devs.

Tips:
- The packages which name has prefix `illogical-impulse-` are defined with local files `PKGBUILD`. There're two types:
  - **Meta packages**, which do not have actual content but only include other packages specified in the array `depends`.
  - **Actual packages**, which not only install dependencies listed in `depends`, but also build packages which have actual content to be installed later.
- For each package included in the local `PKGBUILD`s which name does **not** have prefix `illogical-impulse-`, for example `rsync`, it's either from [Arch Linux Packages](https://archlinux.org/packages) or vendored under `sdata/dist-arch/vendored/` (a local copy of a package that is not in the official repos). Search the package name on Arch Linux Packages, or read the vendored `PKGBUILD`, to get the info (e.g. what executable(s) the package provides).

# Meta packages
## illogical-impulse-apps
The fixed apps that keybinds and the shell launch. Change them in `~/.config/hypr/custom/variables.lua`.
- `firefox`
  - Browser.
- `vim`
  - Text editor.
- `libreoffice-fresh`
  - Office suite.
- `btop`
  - Task manager.

## illogical-impulse-audio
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
- `ffmpeg`
  - Provides `ffplay`, used by Quickshell to play system sounds.

## illogical-impulse-backlight
- `brightnessctl`
  - Used in Hyprland and Quickshell config.
- `ddcutil`
  - Used in Quickshell config.

## illogical-impulse-basic
- `bc`
  - Used in `quickshell/ii/scripts/colors/switchwall.sh` for example.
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
- `libsecret`
  - Provides `secret-tool`, used by the Quickshell keyring service.
- `rsync`
  - Used in install script.
- `go-yq`
  - Used in install script.

## illogical-impulse-fonts-themes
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
- `ttf-rubik-vf` (vendored)
  - Font name: `Rubik`, `Rubik Light`
  - Used in Hyprland, kdeglobals, matugen, qt5ct, qt6ct and Quickshell config.
- `ttf-twemoji` (vendored)
  - Not explicitly used, but it may help as fallback for displaying emoji characters.

## illogical-impulse-hyprland
- `hyprland`
  - Surely needed.
- `hyprsunset`
  - Used in Quickshell config.
- `wl-clipboard`
  - Surely needed.

## illogical-impulse-kde
- `bluedevil`
  - Provides `kcmshell6 kcm_bluetooth` used by Quickshell bluetooth functionality.
- `dolphin`
  - Used in Hyprland and Quickshell config.

## illogical-impulse-portal
- `xdg-desktop-portal`
  - Basic component.
- `xdg-desktop-portal-kde`
  - Basic component.
- `xdg-desktop-portal-gtk`
  - Basic component.
- `xdg-desktop-portal-hyprland`
  - Basic component.

## illogical-impulse-python
The shell's Python scripts run with `/usr/bin/python3`; there is no venv.
- `python-click`, `python-loguru`, `python-tqdm`, `python-gobject`, `gnome-desktop-4`
  - Used in `scripts/thumbnails/thumbgen.py`.
- `python-numpy`, `python-opencv`
  - Used in `scripts/images/*.py` and `scripts/colors/scheme_for_image.py`.
- `python-pillow`, `python-materialyoucolor` (vendored)
  - Used in `scripts/colors/generate_colors_material.py`.
- `kde-material-you-colors` (vendored)
  - Used by the matugen KDE wrapper to theme Qt apps.

## illogical-impulse-screencapture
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

## illogical-impulse-toolkit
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
  - Used in Quickshell config.

## illogical-impulse-widgets
- `matugen`
  - Used in Quickshell.
- `glib2`
  - Provides executable `gsettings`
  - Used in install script, also in matugen and quickshell config.
- `imagemagick`
  - Provides executable: `magick`
  - Used in Quickshell config.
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

# Actual packages
## illogical-impulse-quickshell
- `quickshell`
  - The official Arch package (0.3.2 when this was written).
- Extra dependencies (mainly Qt things) needed by the illogical-impulse Quickshell config:
  `qt6-5compat`, `qt6-avif-image-plugin` (vendored), `qt6-imageformats`, `qt6-svg`,
  `qt6-translations`, `qt6-wayland`, `kirigami`, `kdialog`

## illogical-impulse-bibata-modern-classic-bin
- [source](https://github.com/ful1e5/Bibata_Cursor)
- Used in Hyprland config, not necessary.
