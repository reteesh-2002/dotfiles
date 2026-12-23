# Hyprland Dotfiles

![Desktop Preview](screenshots/preview.jpg)

Lightweight, wallpaper-driven Hyprland setup on CachyOS powered by **Noctalia**, **Kitty**, **Fish**, and **Thunar**.

## Highlights
- **Dynamic Wallpaper Colors**: Changing your wallpaper automatically updates colors across Noctalia bars/widgets, Hyprland borders/groupbars, Hyprlock, Kitty, GTK3/GTK4, Qt6 (`qt6ct`), btop, cava, fastfetch, Zen Browser, and VS Code.
- **Lightweight**: Uses Noctalia's native template engine plus a tiny zero-dependency Rust `theme-sync` daemon.

## Structure
- `hypr/` — `hyprland.conf`, `hyprland.lua`, `hypridle.conf`, `hyprlock.conf`
- `noctalia/` — `settings.toml` (bars, widgets, wallpaper & template config)
- `kitty/` — minimal `kitty.conf`
- `gtk-3.0/` & `gtk-4.0/` — GTK theme settings and Noctalia CSS imports
- `Thunar/` — custom actions (`uca.xml`)

## Keybindings
| Keybind | Action |
|---|---|
| `SUPER + Return` | Open Kitty |
| `SUPER + E` | Open Luciole (falls back to Thunar) |
| `SUPER + D` | Toggle Noctalia Launcher |
| `SUPER + W` | Next wallpaper & re-theme |
| `SUPER + SHIFT + W` | Random wallpaper & re-theme |
| `SUPER + SHIFT + T` | Open theme category / scheme picker (`wallpaper-menu`) |
| `SUPER + Q` | Close window |
| `SUPER + F` | Toggle floating |
| `SUPER + L` | Lock screen (Hyprlock) |
| `Print` / `SUPER + Print` | Noctalia Screenshot & Annotate / Region |

## Install
```bash
git clone https://github.com/reteesh-2002/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
chmod +x install.sh
./install.sh
```
