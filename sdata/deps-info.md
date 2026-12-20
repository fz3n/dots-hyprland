This file contains information about the dependencies.

It mainly describes about `sdata/dist-arch` which is actively maintained by the devs.

Tips:
- The packages which name has prefix `illogical-impulse-` are defined with local files `PKGBUILD`. There're two types:
  - **Meta packages**, which do not have actual content but only include other packages specified in the array `depends`.
  - **Actual packages**, which not only install dependencies listed in `depends`, but also build packages which have actual content to be installed later.
- For each package included in the local `PKGBUILD`s which name does **not** have prefix `illogical-impulse-`, for example `rsync`, it's either from [Arch Linux Packages](https://archlinux.org/packages) or vendored under `sdata/dist-arch/vendored/` (a local copy of a package that is not in the official repos). Search the package name on Arch Linux Packages, or read the vendored `PKGBUILD`, to get the info (e.g. what executable(s) the package provides).

# Meta packages
## illogical-impulse-audio
- `cava`
  - Used in Quickshell config.
- `pavucontrol-qt`
  - Used in Hyprland and Quickshell config.
- `wireplumber`
  - Not explicitly used.
- `pipewire-pulse`
  - not explicitly used.
- `libdbusmenu-gtk3`
  - not explicitly used.
- `playerctl`
  - Used in Hyprland and Quickshell config.

## illogical-impulse-backlight
- `geoclue`
  - Which demo agent used in Quickshell config.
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
- `cmake`
  - Used in building quickshell and MicroTeX.
- `curl`
  - Used in Quickshell config.
- `wget`
  - Used in Quickshell config.
- `ripgrep`
  - Not sure where been used.
- `jq`
  - Widely used.
- `xdg-user-dirs`
  - Used in Hyprland and Quickshell config.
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
- `kitty`
  - Used in fuzzel, Hyprland, kdeglobals and Quickshell config; kitty config is also included as dots.
- `matugen-bin`
  - Used in Quickshell.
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
  - Provide command `kcmshell6 kcm_bluetooth` used by Quickshell bluetooth functionality.
- `gnome-keyring`
  - Provide executable `gnome-keyring-daemon`, used in Hyprland and Quickshell config.
- `networkmanager`
  - Basic component.
- `plasma-nm`
  - Provide command `kcmshell6 kcm_networkmanagement` used by Quickshell network functionality.
- `polkit-kde-agent`
  - Basic component.
- `dolphin`
  - Used in Hyprland and Quickshell config.
- `systemsettings`
  - Used in Hyprland `keybinds.conf`.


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
- `upower`
  - Used in Quickshell config.
- `wtype`
  - Used in Hyprland `scripts/fuzzel-emoji.sh`
- `ydotool`
  - Used in Quickshell config.

## illogical-impulse-widgets
- `fuzzel`
  - Used in Hyprland and Quickshell config; its config is also included.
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


# Actual packages
## illogical-impulse-quickshell-git
- Pinned commit.
- Also with extra dependencies (mainly Qt things) needed by the illogical-impulse Quickshell config.

Extra dependencies.
- `qt6-base`
- `qt6-declarative`
- `qt6-5compat`
- `qt6-avif-image-plugin` (vendored)
- `qt6-imageformats`
- `qt6-multimedia`
- `qt6-positioning`
- `qt6-quicktimeline`
- `qt6-sensors`
- `qt6-svg`
- `qt6-tools`
- `qt6-translations`
- `qt6-virtualkeyboard`
- `qt6-wayland`
- `kirigami`
- `kdialog`
- `syntax-highlighting`
- `vulkan-headers`
- `libdrm`
- `cpptrace`
- `jemalloc`
- `mesa`

## illogical-impulse-bibata-modern-classic-bin
- [source](https://github.com/ful1e5/Bibata_Cursor)
- Used in Hyprland config, not necessary.

## illogical-impulse-microtex-git
- [source](https://github.com/NanoMichael/MicroTeX)
- This package will be installed as `/opt/MicroTeX`.
