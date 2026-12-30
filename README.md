# Windows 11 theme for Omarchy 4

![Preview of the Windows 11 theme: Start menu, taskbar and a window with title-bar buttons](docs/preview.png)

*Mockup drawn from the theme's colours and layout. Icons and fonts depend on your setup.*

> **Note:** This theme hasn't been tested on a real Omarchy desktop yet. If something doesn't work, please [open an issue](https://github.com/SalocinDotTEN/omarchy-windows-11-theme/issues).

Windows 11 dark mode for Omarchy with a plain black wallpaper. It includes:

- **Colours:** Windows 11 dark surfaces (#1c1c1c / #2c2c2c) with the default Win11 blue accent (#60cdff / #0078d4). Terminals use the Windows Terminal "Campbell" scheme. Omarchy generates the matching configs for Alacritty, Ghostty, Kitty, btop, Chromium, Neovim, Helix and the shell.
- **Windows:** 8px rounded corners, a 1px border, soft shadows, acrylic-style blur and Fluent-style pop-in and slide animations.
- **Taskbar:** at the bottom. The Windows logo Start button sits at the bottom-left, followed by your desktops. Weather, tray, network, sound, battery and a clock with the date sit on the right.
- **Start menu:** a Windows 11-style Start menu opens bottom-left above the Start button. It has a search box, a Pinned grid, an "All >" alphabetical app list, and a footer with your user name, Settings and Power. Tap Win or click the logo to open it. Right-click the logo for the Omarchy menu, like Win+X. Edit the pinned apps in `~/.config/omarchy/win11-start/pinned.txt`.
- **Title bars:** every window gets minimise, maximise and close buttons at the top-right (the hyprbars plugin, built with `hyprpm`). Double-click a title bar to maximise.
- **Menus and launcher:** Start-menu grey (#2c2c2c) with no dimmed backdrop.
- **VS Code:** "Default Dark Modern", which is built in.
- **Icons:** Yaru-blue. Run with `--icons` to get Fluent icons in the Windows 11 style instead.
- **Terminal font:** Omarchy's default, CaskaydiaMono Nerd Font. It's the same Cascadia font Windows Terminal uses.
- **Keyboard shortcuts:** these mirror Windows 11. They're only active while this theme is selected.

## Install

```bash
git clone https://github.com/SalocinDotTEN/omarchy-windows-11-theme.git
cd omarchy-windows-11-theme
chmod +x install.sh uninstall.sh
./install.sh            # add --icons for Fluent icons, --no-taskbar to keep your bar, --no-titlebars to skip window buttons
```

The title-bar step compiles a Hyprland plugin, so it asks for your sudo password once to install build tools. It takes a minute or two. If the buttons or the Start button don't show straight away, log out and back in once.
If you switch to another theme without uninstalling, the title bars stay until you log out.

The installer copies the theme to `~/.config/omarchy/themes/windows-11`. It backs up your current `~/.config/omarchy/shell.json`, switches the bar to the taskbar layout and applies the theme.
After that you can pick **Windows 11** from the theme menu (Super+Shift+Ctrl+Space) at any time.

> Install it with the script (a plain copy), **not** with `omarchy theme install <git-url>`.
> Omarchy strips `hyprland.lua` from themes cloned from git, and that file carries the look and all the shortcuts.

Uninstall with `./uninstall.sh`. That restores your old bar, switches you to Tokyo Night and brings back Omarchy's default shortcuts.

## Keyboard shortcuts

| Windows 11 shortcut | What it does here |
|---|---|
| Tap **Win** / Ctrl+Esc | Start menu (app launcher) |
| Win+S / Win+Q / Win+R | Search / Run (app launcher) |
| Win+X | Quick Link menu (Omarchy menu) |
| Win+I | Settings (Omarchy menu) |
| Win+A | Quick Settings (toggles) |
| Win+N | Notification centre |
| Win+W / Win+Alt+D | Widgets / date and calendar |
| Win+E | File Explorer (Nautilus) |
| Ctrl+Shift+Esc | Task Manager (btop) |
| Ctrl+Alt+Del | Security screen (lock, log out, restart, shut down) |
| Win+L | Lock |
| Alt+F4 | Close app |
| Alt+Tab / Alt+Shift+Tab | Switch windows (Omarchy default, unchanged) |
| Win+Up | Maximise |
| Win+Down | Minimise |
| Win+Shift+M | Restore minimised windows |
| Win+Left / Win+Right | Snap window left / right |
| Win+Shift+Left / Right | Move window to the other monitor |
| Win+Z | Snap layouts (switch tiling layout) |
| Win+D / Win+M | Show desktop (press again to go back) |
| Win+Ctrl+D | New virtual desktop |
| Win+Ctrl+Left / Right | Previous / next virtual desktop |
| Win+1…9 | Go to desktop 1…9 (Omarchy default) |
| Win+Tab | Next desktop (Omarchy default) |
| Win+V | Clipboard history |
| Win+. / Win+; | Emoji panel |
| Win+Space | Switch keyboard layout |
| Win+H | Voice typing (when voxtype is installed) |
| Win+Alt+K | Mute or unmute the microphone |
| Win+C | Copilot (web app) |
| Win+P | Display settings |
| Win+Shift+S | Snipping Tool (screenshot of a region) |
| PrtScn | Full-screen screenshot to the clipboard |
| Win+PrtScn | Full-screen screenshot saved to Pictures |
| Win+Alt+R | Start or stop screen recording |
| Win+G | Game Bar (capture menu) |
| Win+Shift+C | PowerToys Color Picker |
| Win+Shift+T | PowerToys Text Extractor (OCR) |
| Win+= / Win+- | Magnifier zoom in / out |
| Win+Pause | System info |
| Win+F1 | List every shortcut |

**Omarchy shortcuts that moved** because Windows uses the same keys:

- Directional focus is now **Win+Ctrl+Shift+Arrows**.
- The Omarchy menu is now **Win+X** (also Win+I).
- Closing a window is **Alt+F4**. Win+W and Win+Q now do what they do on Windows.
- In terminals, paste is Ctrl+Shift+V because Win+V is clipboard history. Win+C opens Copilot, so copy in terminals is Ctrl+Shift+C.
- Every other Omarchy shortcut still works.

**No Linux equivalent:** Cast (Win+K still shows Omarchy's shortcut list), Narrator, Accessibility settings (Win+U), closing a virtual desktop (Win+Ctrl+F4) and taskbar app hotkeys. Win+number switches desktops instead of launching pinned apps.

To change a shortcut, add `o.rebind(...)` lines to `~/.config/hypr/bindings.lua`. That file loads after the theme, so your lines win.

## Optional: real Segoe UI

Segoe UI is proprietary. The AUR package `ttf-ms-win11-auto` pulls it from Microsoft's Windows 11 image. The download is large and it's covered by Microsoft's licence. Omarchy's shell doesn't need it.

## Credits

Built with [SureThing](https://surething.io/invitation?ref=QAN6KQDP&utm_source=invitation&utm_medium=copy_link&utm_campaign=copy_link) (referral link).
