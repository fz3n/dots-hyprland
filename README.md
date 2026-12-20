# modified-dots

A personal fork of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), the
"illogical-impulse" Hyprland and Quickshell desktop by end_4 and its contributors.

The fork removes features to make the desktop simpler and to keep the shell from connecting
to the Internet. It also installs everything that runs as code root-owned under `/usr/share`,
so the home folder holds only settings and generated files. It runs on Arch Linux only.

The fork's shell is called Catalyst. Its packages, install folders and settings folder use
the `catalyst` name so they don't get mixed up with upstream illogical-impulse installs.

All credit for the original design and code goes to the upstream project. Don't report
problems with this fork upstream.

## Changes from upstream

### No network access from the shell
- Removed the left sidebar (AI chat with Gemini, OpenAI, Mistral, OpenRouter and Ollama, the
  anime/booru image browser and the translator), screen translation, Google Lens image search,
  song recognition, weather, launcher web search, favicons, online random wallpapers, the
  update counter, the captive portal button, the Cloudflare WARP toggle, Gemini-based
  translation and wallpaper styling, and website links in the UI.
- Album art is no longer loaded, notifications drop remote images, `qalc` doesn't fetch
  exchange rates, and the shell never opens URLs.
- Removed the Hyprland keybind that sent selected text to a local Ollama model, and the
  GeoClue location agent (with `geoclue` and `qt6-positioning`).
- Removed `./diagnose`, which offered to upload system info to a public pastebin, and
  `./setup virtmon`, which ran a VNC server with no password.

### Arch only
- Removed setup and config for Fedora, Gentoo and Nix, and removed distro detection. The
  installer assumes an Arch-based system.
- No AUR helper: packages that aren't in the official repos are vendored as PKGBUILDs under
  `sdata/dist-arch/vendored` and built with `makepkg`, with pinned sources and checksums.
  These are fonts (including Google Sans Flex, which the installer used to clone into
  `~/.local/share/fonts`), themes,
  `qt6-avif-image-plugin`, `mpvpaper`, `python-materialyoucolor` and
  `kde-material-you-colors`.
- Quickshell comes from the official `quickshell` package (0.3.2), not a self-built
  `quickshell-git`.
- The Python scripts run with `/usr/bin/python3` and pacman packages. There is no uv venv
  and no pip downloads.
- No OpenCV, PyGObject or gnome-desktop: wallpaper thumbnails are made by ImageMagick
  (`scripts/thumbnails/thumbgen.sh`), the image scripts use Pillow and numpy, and the region
  selector's content (image) detection is removed. It still snaps to windows and layers.
- The meta packages list only what the dotfiles use. Removed MicroTeX, fuzzel, wtype,
  systemsettings, polkit-kde-agent, plasma-nm, bc, the Rubik font, qt6-translations and
  unused Qt modules and build tools. Added
  what was used but undeclared (grim, ffmpeg, easyeffects, mpvpaper, libnotify,
  xdg-utils) and a `catalyst-apps` package with firefox, vim, libreoffice and btop.
  Network settings open `nm-connection-editor`.

### Deterministic behavior
- Each role uses one fixed program: kitty, dolphin, firefox, vim, libreoffice,
  pavucontrol-qt and btop. Change them in `~/.config/hypr/custom/variables.lua`.
- No "try this, then that" fallbacks in keybinds, session actions or scripts.
- Every program is called by its absolute path (`/usr/bin/...`) across the dotfiles.
- Removed fish, foot, zsh, starship, eza and wlogout. The shell is bash and the terminal is
  kitty. Hyprland is meant to be started from a display manager such as SDDM.

### Code is root-owned, settings stay in home
The local package `catalyst-shell` (`sdata/dist-arch/catalyst-shell`)
installs the `dots-system/usr/share` tree:

| Installed to | Contents |
|---|---|
| `/usr/share/quickshell/catalyst` | The Quickshell config, its assets and scripts |
| `/usr/share/catalyst-shell/hypr/hyprland` | The default Hyprland Lua config |
| `/usr/share/catalyst-shell/{hypr,hyprlock,kitty,matugen}` | Helper scripts for Hyprland, hyprlock, kitty and matugen |

- The shell is started and addressed with `qs -p /usr/share/quickshell/catalyst`, so a copy in
  `~/.config/quickshell` can't take its place.
- These stay in the home folder:
  - Lua config: `~/.config/hypr/hyprland.lua`, which loads the defaults from `/usr/share`, and
    `~/.config/hypr/custom/*.lua`
  - Shell settings: `~/.config/catalyst/config.json`
  - Generated files: `~/.config/hypr/colors.lua`, `~/.config/hypr/shellOverrides/main.lua`
    and `~/.local/state/quickshell`
- Nothing writes or runs generated scripts in the home folder. The video wallpaper is now
  stored as a path in `~/.local/state/quickshell/user/video_wallpaper`.
- Temporary files (decoded clipboard images, screenshots, logs) go in `$XDG_RUNTIME_DIR`, not
  in shared `/tmp`.
- Removed `./setup exp-update` and `./setup exp-merge`, which pulled from git and merged a
  user-editable copy of the shell.
- Removed `./setup checkdeps`, the experimental `--exp-files` installer (and `go-yq`), the
  keyring storage and lock-screen keyring unlock, and the install steps that removed old
  upstream packages with `pacman -Rdd` and marked previously installed packages as
  dependencies.
- Removed `./setup install --clean`, which cleared a build cache nothing uses anymore.

## Installing

```sh
git clone --recurse-submodules https://github.com/fz3n/modified-dots
cd modified-dots
./setup install
```

`./setup install` shows each command before it runs it. Use `./setup install-files` to
reinstall the shell package and dotfiles after pulling changes. After an upgrade from an older
layout:
- Check `~/.config/hypr/custom/variables.lua`. Its `settingsApp` line should use
  `/usr/share/quickshell/catalyst/settings.qml`.
- Review any `*.new` files the installer left next to existing configs.

Useful keybinds: `Super+/` shows the keybind list, and `Super+Enter` opens a terminal.

## Development

Run the shell from a clone with `qs -p dots-system/usr/share/quickshell/catalyst`. Keybinds that use
`qs ipc` target `/usr/share/quickshell/catalyst`, so run `./setup install-files` to try changes
there.

Python scripts use `/usr/bin/python3`. Add any new dependency to
`sdata/dist-arch/catalyst-python/PKGBUILD`, or vendor it if it isn't in the official
repos. `sdata/deps-info.md` explains what each package is for.

## Credits and license

Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland). Thanks to end_4,
[@clsty](https://github.com/clsty), [@midn8hustlr](https://github.com/midn8hustlr),
[@outfoxxed](https://github.com/outfoxxed) and everyone else credited upstream.

Licensed under the GPL-3.0 (see `LICENSE`). Licenses for code taken from other projects are in
`licenses/`.
