# Hyprland Dotfiles

![Desktop Preview](screenshots/preview.png)

Lightweight, wallpaper-driven Hyprland setup on CachyOS powered by **Noctalia**, **Kitty**, **Fish**, and **Thunar**.

## Highlights
- **Dynamic Wallpaper Colors**: Changing your wallpaper automatically updates colors across Noctalia bars/widgets, Hyprland borders/groupbars, Hyprlock, Kitty, GTK3 (Thunar), GTK4, btop, cava, fastfetch, Zen Browser, and VS Code.
- **Zero Bloat**: Uses Noctalia's native template engine and lightweight shell configs — no heavy background daemons or custom Rust builds.
- **Thunar Integration**: GTK3 dynamic theming (`noctalia.css`), `Tela-dark` icons, `Bibata-Modern-Ice` cursor, and custom right-click actions (*Open Kitty Here*, *Set as Wallpaper*).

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
| `SUPER + E` | Open Thunar |
| `SUPER + D` | Toggle Noctalia Launcher |
| `SUPER + W` | Next wallpaper & re-theme |
| `SUPER + SHIFT + W` | Random wallpaper & re-theme |
| `SUPER + SHIFT + T` | Open theme category / scheme picker (`wallpaper-menu`) |
| `SUPER + Q` | Close window |
| `SUPER + F` | Toggle floating |
| `SUPER + L` | Lock screen (Hyprlock) |
| `Print` / `SUPER + Print` | Screenshot (Swappy / Clipboard) |

## Install
```bash
git clone https://github.com/reteesh-2002/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
chmod +x install.sh
./install.sh
```
