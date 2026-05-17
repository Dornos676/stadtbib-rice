# Stadtbib Rice

> Arch Linux rice inspired by the Stuttgart City Library (Stadtbibliothek Stuttgart).
> **Cyan / white / dark navy** palette on Hyprland.

---

## Stack

| Component      | App                               |
|----------------|-----------------------------------|
| WM             | Hyprland                          |
| Bar            | Waybar                            |
| Terminal       | Kitty                             |
| Launcher       | Walker                            |
| File manager   | Nautilus                          |
| Editor         | Neovim + LazyVim                  |
| Notes          | Obsidian                          |
| Music server   | MPD                               |
| Music client   | rmpc (TUI)                        |
| Notifications  | Dunst                             |
| Wallpaper      | swww                              |
| Lock screen    | Hyprlock                          |
| Idle daemon    | Hypridle                          |
| Display mgr    | SDDM                              |

---

## Prerequisites

A fresh Arch Linux install with:
- A regular user account with `sudo` access
- Internet connection
- Base packages: `base`, `linux`, `linux-firmware`

> Tested at **2560×1600** single monitor. For other resolutions, adjust  
> `monitor=` in `config/hypr/hyprland.conf`.

---

## Quick install

```bash
git clone https://github.com/YOUR_USERNAME/stadtbib-rice.git
cd stadtbib-rice

# Add your wallpaper
cp /path/to/library-wallpaper.jpg assets/wallpaper.jpg

chmod +x install.sh
./install.sh
```

---

## Wallpaper

Place the **Stuttgart City Library** image at `assets/wallpaper.jpg` before running  
the installer. The image posted with this rice is a wide shot of the library's  
atrium with bright cyan/teal seating — search for:  
`"Stadtbibliothek Stuttgart interior" site:unsplash.com` or similar.

The wallpaper is also auto-set on Hyprland launch via `swww` (see `hyprland.conf`).

---

## Color Palette

| Name          | Hex       | Use                         |
|---------------|-----------|-----------------------------|
| Background    | `#0a1628` | Window BG, terminal BG      |
| Surface       | `#162238` | Cards, panels               |
| Overlay       | `#1e2f46` | Hover states                |
| Text          | `#d4eaf7` | Primary text                |
| Subtext       | `#9ab5cc` | Dimmed / secondary text     |
| **Cyan**      | `#00d4e8` | Primary accent, borders     |
| Teal          | `#26c6da` | Secondary accent            |
| Blue          | `#5bc8f5` | Network, tertiary           |
| Green         | `#57d389` | Battery, success            |
| Yellow        | `#f0c070` | Warnings                    |
| Red           | `#f27360` | Errors, close               |
| Purple        | `#a78bfa` | Audio, special              |

---

## Post-install notes

### Music (MPD + rmpc)
```bash
# Add music files to ~/Music/
# Scan library
mpc update

# Open the TUI client
rmpc                          # or Super + M
```

### LazyVim
Run `nvim` once — it will auto-install all plugins. Wait for completion,  
then restart Neovim. The Stadtbib color scheme (`tokyonight-night` with  
cyan overrides) loads automatically.

### Walker launcher
If `walker` fails on first run, try:
```bash
walker --gapplication-service &
```

### VirtualBox notes
- Enable **3D acceleration** in VM settings (Display → Enable 3D Acceleration)
- Set video memory to **128 MB**
- Set monitor resolution to **1920×1080** and change `monitor=` in `hyprland.conf`
- Battery module in waybar shows nothing in a VM — that's expected

---

## File structure

```
stadtbib-rice/
├── install.sh
├── SHORTCUTS.md
├── assets/
│   └── wallpaper.jpg          ← place your wallpaper here
└── config/
    ├── hypr/
    │   ├── hyprland.conf
    │   ├── hyprlock.conf
    │   └── hypridle.conf
    ├── waybar/
    │   ├── config.jsonc
    │   ├── style.css
    │   └── scripts/power-menu.sh
    ├── kitty/kitty.conf
    ├── walker/
    │   ├── config.toml
    │   └── style.css
    ├── mpd/mpd.conf
    ├── rmpc/
    │   ├── config.ron
    │   └── themes/stadtbib.ron
    ├── dunst/dunstrc
    ├── gtk-3.0/settings.ini
    ├── gtk-4.0/gtk.css
    └── nvim/lua/plugins/stadtbib.lua
```

---

## Shortcuts quick reference

See [SHORTCUTS.md](SHORTCUTS.md) or `~/SHORTCUTS.md` after install.

Key ones:

| Shortcut        | Action         |
|-----------------|----------------|
| `Super + Enter` | Terminal       |
| `Super + Space` | Launcher       |
| `Super + E`     | Files          |
| `Super + N`     | Obsidian       |
| `Super + M`     | Music (rmpc)   |
| `Super + Q`     | Close window   |
| `Super + Escape`| Lock screen    |
| `Super + R`     | Resize mode    |
| `Print`         | Screenshot     |
