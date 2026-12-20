# This script is meant to be sourced.
# It's not for directly running.

remove_deprecated_dependencies(){
  printf "${STY_CYAN}[$0]: Removing deprecated dependencies:${STY_RST}\n"
  local list=()
  list+=(illogical-impulse-{microtex,pymyc-aur,oneui4-icons-git})
  list+=(hyprland-qtutils)
  list+=({quickshell,hyprutils,hyprpicker,hyprlang,hypridle,hyprland-qt-support,hyprland-qtutils,hyprlock,xdg-desktop-portal-hyprland,hyprcursor,hyprwayland-scanner,hyprland}-git)
  list+=(matugen-bin)
  # Replaced by illogical-impulse-quickshell, which uses the official quickshell package
  list+=(illogical-impulse-quickshell-git)
  # Replaced by the official adw-gtk-theme and ttf-material-symbols-variable, which conflict with them
  list+=(adw-gtk-theme-git ttf-material-symbols-variable-git)
  for i in ${list[@]};do try sudo pacman --noconfirm -Rdd $i;done
}
# NOTE: `implicitize_old_dependencies()` was for the old days when we just switch from dependencies.conf to local PKGBUILDs.
implicitize_old_dependencies(){
# Convert old dependencies to non explicit dependencies so that they can be orphaned if not in meta packages
  remove_bashcomments_emptylines ./sdata/dist-arch/previous_dependencies.conf ./cache/old_deps_stripped.conf
  readarray -t old_deps_list < ./cache/old_deps_stripped.conf
  pacman -Qeq > ./cache/pacman_explicit_packages
  readarray -t explicitly_installed < ./cache/pacman_explicit_packages

  echo "Attempting to set previously explicitly installed deps as implicit..."
  for i in "${explicitly_installed[@]}"; do for j in "${old_deps_list[@]}"; do
    [ "$i" = "$j" ] && sudo pacman -D --asdeps "$i"
  done; done

  return 0
}

#####################################################################################
# Keep makepkg from resetting sudo credentials
if [[ -z "${PACMAN_AUTH:-}" ]]; then
  export PACMAN_AUTH="sudo"
fi

showfun remove_deprecated_dependencies
v remove_deprecated_dependencies

# Issue #363
case $SKIP_SYSUPDATE in
  true) true;;
  *) v sudo pacman -Syu;;
esac

# makepkg needs base-devel
v sudo pacman -S --needed --noconfirm base-devel

showfun implicitize_old_dependencies
v implicitize_old_dependencies

# Build and install a local PKGBUILD with makepkg.
# All packages in depends/makedepends are either in the official repos (installed by `makepkg -s` through pacman)
# or are vendored under ./sdata/dist-arch/vendored and installed before the meta-packages.
install-local-pkgbuild() {
  local location=$1
  local installflags=$2

  x pushd $location

  # man makepkg:
  # -A, --ignorearch: Ignore a missing or incomplete arch field in the build script.
  # -s, --syncdeps: Install missing dependencies using pacman. When build-time or run-time dependencies are not found, pacman will try to resolve them.
  # -f, --force: build a package even if it already exists in the PKGDEST
  # -i, --install: Install or upgrade the package after a successful build using pacman(8).
  # In https://github.com/end-4/dots-hyprland/issues/823#issuecomment-3394774645 it's suggested to use `sudo pacman -U --noconfirm *.pkg.tar.zst` instead of `makepkg -i`, however it's possible that multiple *.pkg.tar.zst exist, which makes this command not reliable.
  # Flags after the makepkg options (e.g. --needed, --noconfirm, --asdeps) are passed on to pacman.
  x makepkg -Afsi $installflags
  x popd
}

# Vendored copies of packages that are not in the official repos.
# They must be installed before the meta-packages that depend on them.
# python-materialyoucolor must come before kde-material-you-colors, which depends on it.
vendoredpkgs=(./sdata/dist-arch/vendored/{breeze-plus,darkly-bin,gtksourceviewmm,otf-space-grotesk,qt6-avif-image-plugin,ttf-readex-pro,ttf-rubik-vf,ttf-twemoji,python-materialyoucolor,kde-material-you-colors})

for i in "${vendoredpkgs[@]}"; do
  vendorinstallflags="--needed --asdeps"
  $ask && showfun install-local-pkgbuild || vendorinstallflags="$vendorinstallflags --noconfirm"
  v install-local-pkgbuild "$i" "$vendorinstallflags"
done

# Install core dependencies from the meta-packages
metapkgs=(./sdata/dist-arch/illogical-impulse-{audio,backlight,basic,fonts-themes,kde,portal,python,screencapture,toolkit,widgets})
metapkgs+=(./sdata/dist-arch/illogical-impulse-hyprland)
metapkgs+=(./sdata/dist-arch/illogical-impulse-microtex-git)
metapkgs+=(./sdata/dist-arch/illogical-impulse-quickshell)
metapkgs+=(./sdata/dist-arch/illogical-impulse-bibata-modern-classic-bin)

for i in "${metapkgs[@]}"; do
  metainstallflags="--needed"
  $ask && showfun install-local-pkgbuild || metainstallflags="$metainstallflags --noconfirm"
  v install-local-pkgbuild "$i" "$metainstallflags"
done

## Optional dependencies
if pacman -Qs ^plasma-browser-integration$ ;then SKIP_PLASMAINTG=true;fi
case $SKIP_PLASMAINTG in
  true) true;;
  *)
    if $ask;then
      echo -e "${STY_YELLOW}[$0]: NOTE: The size of \"plasma-browser-integration\" is ~600 KiB, but if you don't yet have KDE on your system it'll pull an extra ~600MiB of packages.${STY_RST}"
      echo -e "${STY_YELLOW}It is needed if you want playtime of media in Firefox to be shown on the music controls widget.${STY_RST}"
      echo -e "${STY_YELLOW}Install it? [y/N]${STY_RST}"
      read -p "====> " p
    else
      p=y
    fi
    case $p in
      y) x sudo pacman -S --needed --noconfirm plasma-browser-integration ;;
      *) echo "Ok, won't install"
    esac
    ;;
esac
