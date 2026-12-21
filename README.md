# modified-dots

Hi. This is a personal fork of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), a 
Hyprland and Quickshell environment. I'm a big fan of the design choices from the 
project. It just feels too bloated for my purposes, and it keeps growing.

The fork, called 'catalyst' or 'catalyst-shell' in the install directory, removes a 
significant number of features from illogical-impulse that I strongly feel do not 
belong in a graphical shell, such as apps that interact with the Internet, timers, 
note taking tools, AI assistants, image searchers, or anything else that would be 
better suited in some other bubblewrapped application due to the potential security 
risks or the need for something more feature filled.

There are also several performance improvements, bug fixes, and layout changes I've made
over more than a year of using the shell. 

Code, such as the QML, python, and shell scripts for this project, are placed in 
`/usr/share` by the installer, to prevent a userland application from modifying the code
without root privileges. The `~/.config` folder still holds user setting overrides. 

Installer support has been stripped for anything but Arch Linux, mostly because these 
dotfiles are for personal use, and I don't use the other distributions.

Nearly every change in this repo has come from prompting Claude Opus 5.5, including the 
summary that follows in this README, so take that with a grain of salt. The earliest 
changes are feature removals in huge PRs to remove several thousand lines and dozens of files
of unwanted code at a time. The later ones are bug fixes that are more surgical that I
tested myself. I shared my old modiied QML with Claude to carry over my changes to 
a newer version of illogical-impulse. I've read through each change: mostly the use of an 
agent is to speed a process up that used to take me ages in comparison. 

If you don't like the code here, I'm probably not going to respond to any raised issues.
Fork it and take it up with an agent. This is a brave new world where we can all safely 
run custom software on our computers, and ask our computer to change it. It all feels very
cyberpunk.

Everything that follows is a summary of changes prompted from Claude:

## Changes from upstream

### Security

**No network access from the shell**
- Removed every shell feature that opened a network connection, including to localhost.
  The full list is under Removed features below. ([#1])
- Album art is never loaded. Notifications drop remote images and `<img>` tags. `qalc`
  doesn't fetch exchange rates. The shell never opens URLs. ([#1])
- Removed the keybind that sent selected text to a local Ollama server, and the GeoClue
  location agent with `geoclue` and `qt6-positioning`. ([#9])
- Removed `./diagnose`, which offered to upload system info to a public pastebin, and
  `./setup virtmon`, which ran a VNC server with no password. ([#22])

**Code can only change through pacman**
- The shell, its scripts and the default Hyprland config install root-owned under
  `/usr/share` from a local package. The home folder holds only settings and generated
  files. ([#6])
- The shell is started and addressed with `qs -p /usr/share/quickshell/catalyst`, so a copy
  in `~/.config/quickshell` can't take its place. ([#6])
- Nothing writes or runs generated scripts in the home folder. The video wallpaper is stored
  as a path that a fixed script reads. ([#6])
- Python scripts run with `/usr/bin/python3` and pacman packages. There's no uv venv and no
  pip downloads. ([#7])
- No AUR helper. Packages outside the official repos are vendored PKGBUILDs with pinned
  sources and checksums, built with `makepkg`. ([#5], [#22])
- Every program is called by its absolute path (`/usr/bin/...`), so `PATH` can't redirect
  it. ([#3])

**Safer handling of files and input**
- Temporary files (decoded clipboard images, screenshots, logs) moved from shared `/tmp` to
  `$XDG_RUNTIME_DIR`. Another user could pre-create the old folders, read the files or plant
  symlinks. ([#7])
- The Hyprland override writer no longer pastes values into `bash -c` or into Lua code. A
  quote or `$(...)` in a setting could run code. It now escapes values, checks keys, writes
  only the user's own file, and locks it while writing. ([#26])
- `switchwall.sh` never writes `config.json`. It prints the values to set, and the shell
  saves only three whitelisted keys. ([#24])
- Removed a thumbnail fallback that ran ImageMagick through `bash -c` with the file path
  pasted in. Thumbnails are written with private permissions through a temp file. ([#31])
- The background no longer runs ImageMagick on whatever file is set as the wallpaper. ([#19])
- Clipboard copy uses `printf '%s'`, wallpaper folder checks run `find` without a shell, and
  lock and unlock talk to Hyprland's socket instead of running `bash` and `hyprctl`. ([#36])
- Removed keyring storage and the lock screen's "Also unlock keyring" option. ([#22])

**Lock screen**
- Audited the lock screen for ways past it without the password. None unlock it or reach the
  session: only PAM success unlocks it, and a crash or killed shell leaves it locked. ([#41])
- The lock screen could show windows behind it with a video wallpaper, or when one monitor
  had no workspace. It now always draws an opaque backdrop, and a monitor without a
  workspace no longer stops the others from switching away. ([#41])

### Removed features

**Networked features** ([#1], [#9])
- The left sidebar: AI chat (Gemini, OpenAI, Mistral, OpenRouter, Ollama), the anime/booru
  image browser and the translator
- Screen translation, Google Lens image search and song recognition
- Weather, launcher web search, favicons and online random wallpapers
- The update counter, captive portal button and Cloudflare WARP toggle
- The floating image overlay, Gemini translation and wallpaper styling, and website links
- The Ollama keybind and the GeoClue agent

**Shell features**
- The welcome window, the timer and pomodoro, and the todo list ([#12])
- Translations. The shell uses its English strings directly. ([#13])
- The Windows-style "waffle" layout, anti-flashbang, work safety, weeb policy, the conflict
  killer, and the crosshair, FPS limiter and recorder overlay widgets. Screen recording
  still works from the region selector. ([#15])
- The region selector's content (image) detection. It still snaps to windows and
  layers. ([#32])
- The vertical bar, the classic quick-toggle style, the dock, 17 unused files and 18 global
  shortcuts that nothing bound ([#36])
- The on-screen keyboard and its `Ydotool` service ([#38])
- The cookie clock style. The clock is always the digital one. ([#39])

**Setup and system**
- Fedora, Gentoo and Nix support, and distro detection. It runs on Arch only. ([#2])
- fish, foot, zsh, starship, eza and their tty1 autostart. The shell is bash and the
  terminal is kitty. ([#4])
- wlogout, hyprshot and the "if this isn't installed, try that" fallbacks ([#3])
- yay ([#5]), the self-built `quickshell-git` ([#7]), and upstream's `.github` folder ([#8])
- `./setup exp-update` and `exp-merge` ([#6]), `checkdeps`, the `--exp-files` installer and
  the `pacman -Rdd` cleanup steps ([#22]), and `install --clean` ([#25])
- Unused packages: MicroTeX, fuzzel, wtype, systemsettings, polkit-kde-agent, plasma-nm,
  unused Qt modules and build tools ([#10]), go-yq ([#22]), qt6-translations, the Rubik
  font and bc ([#30]), PyGObject and gnome-desktop-4 ([#31]), and OpenCV ([#32])
- Unused script options and code paths in the color, image, thumbnail and kitty scripts
  ([#27], [#28], [#29])

### Bug fixes

**Shell**
- The "Force specific monitor" notification setting did nothing, and its popup threw an
  error. A bar group bound to a property that no longer existed. ([#11])
- Layers were refreshed on every Hyprland event except layer events. Clipboard history was
  read twice for each copy. ([#16])
- Fixed a broken Hyprland `keyword animation` call, Super+M for media controls, a crash in
  emoji search, a notification timer crash when a popup was dismissed early, and the night
  light's mangled `hyprsunset` command. ([#36])
- The cheatsheet opened at login and couldn't close. A "special" workspace pill showed
  without monitor data. The session screen was invisible without a focused monitor. ([#38])
- Bar popups in the top-right corner were cut off at the screen edge. ([#35])
- Fixed delays that papered over race conditions in the theme loader, overview drag and
  clipboard. ([#18])
- The clock was placed as if it were a 300×300 box, whatever its size. Password dots
  animated the last dot instead of the one at the cursor. ([#40])
- Wallpapers with upper-case extensions such as `.JPG` or `.WEBM` got no thumbnail, and AVIF
  and BMP files were listed but never thumbnailed. ([#42])
- Picking a color theme in Settings often applied the previously selected one, because the
  color script read the config file before the new choice was saved.
- The sidebar calendar kept highlighting an old day after midnight. It now follows the
  date, including across a month or year change and after a suspend. ([#46])
- Adding or removing a quick toggle in edit mode left other toggles showing the wrong icon,
  often a duplicate of another one.

**Scripts**
- The EasyEffects toggle never turned EasyEffects off (`pkill` never matched). The hyprlock
  caps lock and battery scripts only worked by accident. `record.sh` was rewritten. ([#23])
- Color generation crashed on grayscale PNGs with transparency, on single-frame GIFs and
  with no arguments. ([#27])
- On small screens the clock could be placed partly off screen, and kitty search crashed
  without a window id. ([#29])
- A user's own Hyprland files were skipped when `XDG_CONFIG_HOME` was set. ([#26])

**Installer**
- `$ask` was run as a command, prompts looped forever without a terminal, and many paths
  weren't quoted. ([#25])
- Every install reset the shell's Hyprland overrides file. It's now installed only when
  missing. ([#6])

### Efficiency
- Hyprland data comes from Quickshell's own Hyprland objects and socket. No `hyprctl`
  processes are started, and each event refreshes only what it can change, coalesced over
  50 ms. ([#16], [#21])
- Wi-Fi uses Quickshell's NetworkManager D-Bus module instead of parsing `nmcli` output, and
  scans only while the Wi-Fi dialog is open. ([#17])
- Clipboard history is read only when a panel that shows it opens. Each copy runs
  `cliphist store` directly instead of a bash shell plus a Quickshell IPC client. ([#20])
- Fewer processes and timers: uptime once a minute, CPU frequency from sysfs, user and
  session from the environment, and no 1 ms timer hacks. ([#18])
- Brightness steps run one process, DDC detection is opt-in, and night light changes are
  throttled. Keybinds use global shortcuts instead of starting `qs ipc call` each
  press. ([#36])
- Launcher results are plain objects, `qalc` runs only for math, and the right sidebar,
  overview and wallpaper folder load on first use. ([#36])
- System sounds play with `pw-play` instead of `ffplay`, directory icons are picked by file
  extension instead of running `file`, and idle buttons no longer hold offscreen
  layers. ([#36])
- Notification history is capped at 100 and written at most once a second. ([#36])
- Hidden bar items (active window, media, util buttons, tray, battery) are created only
  while they show. ([#38])
- The wallpaper is sized from a small probe image instead of an ImageMagick process. ([#19])
- `switchwall.sh` reads its settings with one `jq` call, and `applycolor.sh` fills each
  template with one `sed` run. ([#24])
- `least_busy_region.py` scores every region at once with numpy. ([#29])
- The screen snip opens faster: its frozen-screen capture skips PNG compression, which
  was most of the wait before the selector appeared.
- Dropping OpenCV, PyGObject and gnome-desktop saves about 640 MB of packages. ([#31], [#32])

### Reorganization
- The shell is renamed from illogical-impulse to Catalyst: packages `catalyst-*`, folders
  `/usr/share/quickshell/catalyst`, `/usr/share/catalyst-shell` and
  `~/.config/catalyst`. ([#34])
- Code moved to `/usr/share` through the `catalyst-shell` package, with Hyprland's default
  Lua config loaded from there ([#6]). See the table below.
- Shell modules are flatter: `modules/catalyst/*` became `modules/*`, the two lock folders
  became `modules/lock`, and the panel list lives in `shell.qml`. ([#36])
- Shared helpers replace repeated code: `PanelControls` gives each panel its IPC target and
  shortcut, `PopupPanel` handles popup focus, and one `QuickToggle` delegate replaces 13
  wrappers. ([#36])
- The meta packages list only what the dotfiles use, regrouped by role. Packages that were
  used but undeclared (grim, ffmpeg, easyeffects, mpvpaper, libnotify, xdg-utils) are now
  listed, and a new `catalyst-apps` holds the fixed apps. ([#10], [#30])
- Python dependencies come from pacman ([#7]), and the thumbnail script is bash with
  ImageMagick ([#31]).
- `switchwall.sh` and `applycolor.sh` are split into small functions ([#24]), and the
  installer's rsync helpers are one function ([#25]).

### Other changes
- Each role uses one fixed program: kitty, dolphin, firefox, vim, libreoffice,
  pavucontrol-qt and btop. Change them in `~/.config/hypr/custom/variables.lua`. ([#3])
- Hyprland is meant to be started from a display manager such as SDDM. ([#4])
- Network settings open `nm-connection-editor`. ([#10])
- The clock (`[hh:mm]`) and battery sit in the top-right indicator button. Hovering the clock
  shows the date. The media item hides when nothing plays. ([#35])
- The battery's charging bolt animates in and out. ([#40])
- The wallpaper selector lists video wallpapers, with their first frame as the thumbnail and
  a play badge. ([#42])
- The sidebar calendar fills the width of its card, and Settings > General > Calendar sets
  whether weeks start on Monday or Sunday. ([#46])
- The background clock has a thin outline in a contrasting theme color, so it stands out
  from the wallpaper. A switch in the background settings turns it off. ([#48])

### Where things are installed
The local package `catalyst-shell` (`sdata/dist-arch/catalyst-shell`) installs the
`dots-system/usr/share` tree:

| Installed to | Contents |
|---|---|
| `/usr/share/quickshell/catalyst` | The Quickshell config, its assets and scripts |
| `/usr/share/catalyst-shell/hypr/hyprland` | The default Hyprland Lua config |
| `/usr/share/catalyst-shell/{hypr,hyprlock,kitty,matugen}` | Helper scripts for Hyprland, hyprlock, kitty and matugen |

These stay in the home folder:
- Lua config: `~/.config/hypr/hyprland.lua`, which loads the defaults from `/usr/share`, and
  `~/.config/hypr/custom/*.lua`
- Shell settings: `~/.config/catalyst/config.json`
- Generated files: `~/.config/hypr/colors.lua`, `~/.config/hypr/shellOverrides/main.lua` and
  `~/.local/state/quickshell`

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

[#1]: https://github.com/fz3n/modified-dots/pull/1
[#2]: https://github.com/fz3n/modified-dots/pull/2
[#3]: https://github.com/fz3n/modified-dots/pull/3
[#4]: https://github.com/fz3n/modified-dots/pull/4
[#5]: https://github.com/fz3n/modified-dots/pull/5
[#6]: https://github.com/fz3n/modified-dots/pull/6
[#7]: https://github.com/fz3n/modified-dots/pull/7
[#8]: https://github.com/fz3n/modified-dots/pull/8
[#9]: https://github.com/fz3n/modified-dots/pull/9
[#10]: https://github.com/fz3n/modified-dots/pull/10
[#11]: https://github.com/fz3n/modified-dots/pull/11
[#12]: https://github.com/fz3n/modified-dots/pull/12
[#13]: https://github.com/fz3n/modified-dots/pull/13
[#15]: https://github.com/fz3n/modified-dots/pull/15
[#16]: https://github.com/fz3n/modified-dots/pull/16
[#17]: https://github.com/fz3n/modified-dots/pull/17
[#18]: https://github.com/fz3n/modified-dots/pull/18
[#19]: https://github.com/fz3n/modified-dots/pull/19
[#20]: https://github.com/fz3n/modified-dots/pull/20
[#21]: https://github.com/fz3n/modified-dots/pull/21
[#22]: https://github.com/fz3n/modified-dots/pull/22
[#23]: https://github.com/fz3n/modified-dots/pull/23
[#24]: https://github.com/fz3n/modified-dots/pull/24
[#25]: https://github.com/fz3n/modified-dots/pull/25
[#26]: https://github.com/fz3n/modified-dots/pull/26
[#27]: https://github.com/fz3n/modified-dots/pull/27
[#28]: https://github.com/fz3n/modified-dots/pull/28
[#29]: https://github.com/fz3n/modified-dots/pull/29
[#30]: https://github.com/fz3n/modified-dots/pull/30
[#31]: https://github.com/fz3n/modified-dots/pull/31
[#32]: https://github.com/fz3n/modified-dots/pull/32
[#34]: https://github.com/fz3n/modified-dots/pull/34
[#35]: https://github.com/fz3n/modified-dots/pull/35
[#36]: https://github.com/fz3n/modified-dots/pull/36
[#38]: https://github.com/fz3n/modified-dots/pull/38
[#39]: https://github.com/fz3n/modified-dots/pull/39
[#40]: https://github.com/fz3n/modified-dots/pull/40
[#41]: https://github.com/fz3n/modified-dots/pull/41
[#42]: https://github.com/fz3n/modified-dots/pull/42
[#46]: https://github.com/fz3n/modified-dots/pull/46
[#48]: https://github.com/fz3n/modified-dots/pull/48
