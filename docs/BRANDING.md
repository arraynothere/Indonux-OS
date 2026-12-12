# Branding

## Assets

| File | Use |
|------|-----|
| `branding/icon.png` | Master emblem (512x512, transparent). Everything else is derived from it. |
| `branding/banner.png` | Wordmark image for the README and the website |
| `branding/ascii/banner.ansi` | Colored terminal banner (login, `indonux-banner`) |
| `branding/ascii/banner.txt` | Plain banner (logs, documents) |
| `branding/ascii/emblem.ansi` | Emblem used by fastfetch |

Regenerate derived files after changing the master icon: `make assets`. This rewrites the banners, wallpapers, application icons and the boot splash images.

## Colors

| Name | Hex | Use |
|------|-----|-----|
| Indonux red | `#ec162c` | Emblem, accents, prompt |
| Accent dark | `#c4122f` | Selection, buttons |
| Dim red | `#600a10` | Secondary emblem parts |
| Terminal background | `#0b0203` | Terminals, panels |
| Foreground | `#e6dcdc` | Text |

## Fonts

JetBrainsMono Nerd Font for terminals, Noto Sans for the interface.

## Wallpapers

Installed in `/usr/share/backgrounds/indonux/`. Change the wallpaper with the desktop right-click menu (Desktop Settings) or `indonux-wallpaper <image>`.
