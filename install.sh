#!/bin/bash
# Windows 11 theme for Omarchy 4 — installer.
#
#   ./install.sh                 theme + shortcuts + taskbar + Start menu + title-bar buttons
#   ./install.sh --no-taskbar    keep your current bar layout/position
#   ./install.sh --no-titlebars  skip the minimize/maximize/close title bars (hyprbars)
#   ./install.sh --icons         also install the Fluent (Windows 11 style) icon theme from the AUR

set -euo pipefail

THEME_NAME="windows-11"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$THEME_NAME"
THEMES_DIR="$HOME/.config/omarchy/themes"
DEST="$THEMES_DIR/$THEME_NAME"
SHELL_JSON="$HOME/.config/omarchy/shell.json"
BACKUP="$HOME/.config/omarchy/shell.json.pre-windows-11"
OMARCHY_SRC="${OMARCHY_PATH:-/usr/share/omarchy}"

PLUGIN_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/win11.start"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/win11.start"
PINNED="$HOME/.config/omarchy/win11-start/pinned.txt"

WITH_TASKBAR=1
WITH_ICONS=0
WITH_TITLEBARS=1
for arg in "$@"; do
  case "$arg" in
    --no-taskbar) WITH_TASKBAR=0 ;;
    --no-titlebars) WITH_TITLEBARS=0 ;;
    --icons) WITH_ICONS=1 ;;
    -h|--help) sed -n 2,8p "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

say() { printf '\e[36m==>\e[0m %s\n' "$*"; }
die() { printf '\e[31mError:\e[0m %s\n' "$*" >&2; exit 1; }

# 1. Preconditions
command -v omarchy-theme-set >/dev/null || die "omarchy-theme-set not found. Is this an Omarchy install?"
command -v jq >/dev/null || die "jq is required (sudo pacman -S jq)."
[[ -d $SRC_DIR ]] || die "Theme folder not found next to this script: $SRC_DIR"
if [[ ! -f $HOME/.config/hypr/hyprland.lua ]]; then
  die "This theme targets Omarchy 4 (Lua Hyprland config). Run 'omarchy update' first, then re-run this installer."
fi

# 2. Copy the theme (a plain copy, not a git clone, so Omarchy trusts its hyprland.lua)
say "Installing theme to $DEST"
mkdir -p "$THEMES_DIR"
rm -rf "$DEST"
cp -r "$SRC_DIR" "$DEST"
rm -rf "$DEST/.git"
chmod +x "$DEST"/bin/*

# 3. Optional Windows 11-style icons
if (( WITH_ICONS )); then
  if command -v yay >/dev/null; then
    say "Installing Fluent icon theme (AUR: fluent-icon-theme-git)"
    yay -S --needed --noconfirm fluent-icon-theme-git || say "Icon install failed. Keeping Yaru-blue."
  else
    say "yay not found. Skipping the icon theme."
  fi
  for candidate in Fluent-dark Fluent; do
    if [[ -d /usr/share/icons/$candidate || -d $HOME/.local/share/icons/$candidate ]]; then
      echo "$candidate" >"$DEST/icons.theme"
      say "Icon theme set to $candidate"
      break
    fi
  done
fi

# 4. Windows 11 Start button + Start menu (omarchy-shell plugin)
say "Installing the Windows 11 Start menu plugin"
mkdir -p "$(dirname "$PLUGIN_DEST")" "$(dirname "$PINNED")"
rm -rf "$PLUGIN_DEST"
cp -r "$PLUGIN_SRC" "$PLUGIN_DEST"
rm -f "$PLUGIN_DEST/pinned.txt"
[[ -f $PINNED ]] || cp "$PLUGIN_SRC/pinned.txt" "$PINNED"
if command -v omarchy-plugin-validate >/dev/null; then
  omarchy-plugin-validate "$PLUGIN_DEST" >/dev/null || die "Start menu plugin failed validation."
fi
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

# 5. Title bars with minimize / maximize / close (hyprbars, built via hyprpm)
if (( WITH_TITLEBARS )); then
  if command -v hyprpm >/dev/null; then
    say "Building Windows-style title bars (hyprbars). This takes a minute the first time."
    sudo pacman -S --needed --noconfirm cmake meson cpio pkgconf git gcc >/dev/null || true
    if hyprpm update && { hyprpm list 2>/dev/null | grep -qi hyprbars || hyprpm add https://github.com/hyprwm/hyprland-plugins; } \
      && hyprpm enable hyprbars && hyprpm reload -n; then
      say "Title bars enabled"
    else
      say "Couldn't build hyprbars. Everything else still works; re-run later with a fresh 'hyprpm update'."
    fi
  else
    say "hyprpm not found. Skipping title bars."
  fi
  rm -f "${XDG_RUNTIME_DIR:-/tmp}/win11-titlebars.tried"
fi

# 6. Windows 11 taskbar: bottom, Start + desktops on the left, tray and clock on the right
if (( WITH_TASKBAR )); then
  say "Configuring the bar as a Windows 11 taskbar"
  if [[ -f $SHELL_JSON ]]; then
    [[ -f $BACKUP ]] || cp "$SHELL_JSON" "$BACKUP"
    base="$SHELL_JSON"
  elif [[ -f $OMARCHY_SRC/config/omarchy/shell.json ]]; then
    echo '{"none":true}' >"$BACKUP.none"
    base="$OMARCHY_SRC/config/omarchy/shell.json"
  else
    base=""
  fi
  tmp=$(mktemp)
  if [[ -n $base ]]; then
    jq --slurpfile bar "$DEST/taskbar.json" '.bar = $bar[0]' "$base" >"$tmp"
  else
    jq -n --slurpfile bar "$DEST/taskbar.json" '{version: 1, bar: $bar[0], plugins: []}' >"$tmp"
  fi
  mkdir -p "$(dirname "$SHELL_JSON")"
  mv "$tmp" "$SHELL_JSON"
  omarchy bar position bottom >/dev/null 2>&1 || true
else
  omarchy plugin enable win11.start --section left --index 0 >/dev/null 2>&1 || true
fi
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

# 7. Apply
say "Applying theme"
omarchy-theme-set "$THEME_NAME"
hyprctl reload >/dev/null 2>&1 || true

cat <<'EOF'

Windows 11 theme installed.
  * Wallpaper: plain black
  * Windows shortcuts: active while this theme is selected (see README.md)
  * Start button bottom-left: tap Win or click the logo. Edit pinned apps in
    ~/.config/omarchy/win11-start/pinned.txt
  * Win+X (or right-click Start) for the Omarchy menu, Win+F1 for all shortcuts
  * If the title-bar buttons or Start button don't show yet, log out and back in once
  * To uninstall: ./uninstall.sh
EOF
