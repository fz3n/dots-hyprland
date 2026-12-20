# Contributing

- Please, please, please, make multiple PRs if you have many features/fixes, and don't shove your personal changes along with the PR, including changed defaults
- We can accept features that we do not personally want, but in that case we will ask you to make it configurable/optionally loaded.
- If you want to start working on something _big_ to contribute, it might be a good idea to ask first to not waste your effort (but if you've already done it for yourself, it doesn't hurt to submit).

# Translations

See `dots/.config/quickshell/ii/translations/tools`

# Code

## Dynamic loading

- If something's not always necessary, especially when guarded by a config option to enable/disable, put it in a `Loader`
  - Note that you will need to declare positioning properties (like `anchors`) in the `Loader`, not the `sourceComponent`
  - When something that's to be dynamically loaded doesn't affect its parent layout, you can have a fading animation by using FadeLoader and set the `shown` prop instead of `active` and `visible`

## Practical concerns

- Make sure what you add does not require significant resources for a minor purpose or harm usability just for the sake of looking nice. The dotfiles must remain practical for daily driving.
- If there is something really fancy and impractical anyway, add a config option for it and make sure it's disabled by default (example: constantly rotating background clock)

## Style

- Spaces
  - Space properties and children data into meaningful groups. (but of course, don't use 2+ blanks in a row)
  - Put spaces between text and operators: `if (condition) { ... } else { ... }` instead of `if(condition){ ... }else{ ... }`
- As you can see, it's pretty easy to use lots of nesting. There's no hard limit, end-4 himself nests a lot too, but avoid/mitigate that:
  - Prefer early return: Use something like `if (!condition) return; doStuff();` instead of `if (condition) { doStuff() }`
  - If you feel it's a bother to refractor something into a new file, remember there's `component` to declare reusable components in the same file.

# Setting up

The following instruction assumes that you have an Arch(-based) Linux system.

## Complete

_Might not be necessary depending on what you change, but this is recommended._

- [Install](https://ii.clsty.link/en/ii-qs/01setup/) the dotfiles (if you don't wanna replace your stuff completely, do it on a new user).
- Make changes, copy changes to a fork, create PR.

## Partially working shell

_Most stuff in the shell will work but not everything._

- Install Hyprland (`sudo pacman -S hyprland`) and the pinned development version of Quickshell (`cd sdata/dist-arch/illogical-impulse-quickshell-git && makepkg -si`).
- Run the shell straight from this repository (see Running below). The installer puts it root-owned under `/usr/share/quickshell/ii` with the `illogical-impulse-shell` package.

## Extra setup for Quickshell
- Quickshell-specific LSP setup: Run `touch dots-system/usr/share/quickshell/ii/.qmlls.ini` in your clone for proper LSP support.
- Hint for VSCode: Get the official "Qt Qml" extension, go to its settings and change custom exe path to `/usr/bin/qmlls6`.

## Python
Python scripts run with `/usr/bin/python3` and packages from pacman. If a script needs a new package, add its `python-*` package to `sdata/dist-arch/illogical-impulse-python/PKGBUILD` (or vendor it under `sdata/dist-arch/vendored` if it isn't in the official repos).

# Running

- Launch Hyprland (not the "uwsm-managed" one)
- For the shell:
  - Open `dots-system/usr/share/quickshell/ii` from your clone in your code editor.
  - In a terminal run `pkill qs; qs -p dots-system/usr/share/quickshell/ii` to start the shell in the terminal (for logs).
  - Make edits in the opened folder. Changes are reloaded live.
  - Keybinds that use `qs ipc` target `/usr/share/quickshell/ii`, so they don't reach a shell started from the clone. Run `./setup install-files` to install your changes.
