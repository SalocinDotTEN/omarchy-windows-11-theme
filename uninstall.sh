#!/bin/bash
# Remove the Windows 11 theme and restore your previous bar layout.
#   ./uninstall.sh [fallback-theme]   (default: tokyo-night)

set -euo pipefail

FALLBACK="${1:-tokyo-night}"
DEST="$HOME/.config/omarchy/themes/windows-11"
SHELL_JSON="$HOME/.config/omarchy/shell.json"
BACKUP="$HOME/.config/omarchy/shell.json.pre-windows-11"

if [[ -f $BACKUP ]]; then
  mv "$BACKUP" "$SHELL_JSON"
  echo "Restored your previous bar layout."
elif [[ -f $BACKUP.none ]]; then
  rm -f "$BACKUP.none" "$SHELL_JSON"
  echo "Removed the taskbar layout (back to Omarchy's default bar)."
fi

omarchy-theme-set "$FALLBACK"
rm -rf "$DEST"

# Start menu plugin and title bars
omarchy plugin disable win11.start >/dev/null 2>&1 || true
rm -rf "$HOME/.config/omarchy/plugins/win11.start"
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
if command -v hyprpm >/dev/null; then
  hyprpm disable hyprbars >/dev/null 2>&1 || true
  hyprpm reload >/dev/null 2>&1 || true
fi
rm -f "${XDG_RUNTIME_DIR:-/tmp}/win11-titlebars.tried"
echo "Pinned-app list kept at ~/.config/omarchy/win11-start/pinned.txt (delete it if you like)."
echo "Windows 11 theme removed. Active theme: $FALLBACK. Omarchy's default shortcuts are back."
echo "If the bar looks stale, log out and back in (or run: omarchy restart shell)."
