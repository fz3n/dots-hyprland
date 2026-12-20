# This script is meant to be sourced.
# It's not for directly running.

# shellcheck shell=bash

#####################################################################################
# Keep makepkg from resetting sudo credentials
if [[ -z "${PACMAN_AUTH:-}" ]]; then
  export PACMAN_AUTH="sudo"
fi

# Issue #363
if [[ $SKIP_SYSUPDATE != true ]]; then
  v sudo pacman -Syu
fi

# makepkg needs base-devel
v sudo pacman -S --needed --noconfirm base-devel

# Build and install a local PKGBUILD with makepkg.
# All packages in depends/makedepends are either in the official repos (installed by `makepkg -s` through pacman)
# or are vendored under ./sdata/dist-arch/vendored and installed before the meta-packages.
install-local-pkgbuild() {
  # Usage: install-local-pkgbuild <dir> [pacman flags...]
  local location="$1"
  shift

  x pushd "$location"

  # man makepkg:
  # -A, --ignorearch: Ignore a missing or incomplete arch field in the build script.
  # -s, --syncdeps: Install missing dependencies using pacman. When build-time or run-time dependencies are not found, pacman will try to resolve them.
  # -f, --force: build a package even if it already exists in the PKGDEST
  # -i, --install: Install or upgrade the package after a successful build using pacman(8).
  # In https://github.com/end-4/dots-hyprland/issues/823#issuecomment-3394774645 it's suggested to use `sudo pacman -U --noconfirm *.pkg.tar.zst` instead of `makepkg -i`, however it's possible that multiple *.pkg.tar.zst exist, which makes this command not reliable.
  # Flags after the makepkg options (e.g. --needed, --noconfirm, --asdeps) are passed on to pacman.
  x makepkg -Afsi "$@"
  x popd
}

# Vendored copies of packages that are not in the official repos.
# They must be installed before the meta-packages that depend on them.
# python-materialyoucolor must come before kde-material-you-colors, which depends on it.
vendoredpkgs=(./sdata/dist-arch/vendored/{breeze-plus,darkly-bin,mpvpaper,otf-space-grotesk,qt6-avif-image-plugin,ttf-google-sans-flex,ttf-readex-pro,ttf-rubik-vf,ttf-twemoji,python-materialyoucolor,kde-material-you-colors})

installflags=()
if [[ $ask == true ]]; then
  showfun install-local-pkgbuild
else
  installflags=(--noconfirm)
fi

for i in "${vendoredpkgs[@]}"; do
  v install-local-pkgbuild "$i" --needed --asdeps "${installflags[@]}"
done

# Install core dependencies from the meta-packages
metapkgs=(./sdata/dist-arch/illogical-impulse-{apps,audio,backlight,basic,fonts-themes,kde,portal,python,screencapture,toolkit,widgets})
metapkgs+=(./sdata/dist-arch/illogical-impulse-hyprland)
metapkgs+=(./sdata/dist-arch/illogical-impulse-quickshell)
metapkgs+=(./sdata/dist-arch/illogical-impulse-bibata-modern-classic-bin)

for i in "${metapkgs[@]}"; do
  v install-local-pkgbuild "$i" --needed "${installflags[@]}"
done

## Optional dependencies
if pacman -Q plasma-browser-integration &>/dev/null; then SKIP_PLASMAINTG=true; fi
if [[ $SKIP_PLASMAINTG != true ]]; then
  if [[ $ask == true ]]; then
    echo -e "${STY_YELLOW}[$0]: NOTE: The size of \"plasma-browser-integration\" is ~600 KiB, but if you don't yet have KDE on your system it'll pull an extra ~600MiB of packages.${STY_RST}"
    echo -e "${STY_YELLOW}It is needed if you want playtime of media in Firefox to be shown on the music controls widget.${STY_RST}"
    echo -e "${STY_YELLOW}Install it? [y/N]${STY_RST}"
    read -p "====> " p
  else
    p=y
  fi
  case $p in
    [yY]) x sudo pacman -S --needed --noconfirm plasma-browser-integration ;;
    *) echo "Ok, won't install"
  esac
fi
