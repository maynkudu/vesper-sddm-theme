# Vesper SDDM Theme

A Qt 6 login screen for SDDM with optional [Caelestia](https://github.com/caelestia-dots/shell) sync. Start typing to move the clock up and reveal the password field. Each keystroke appears as a shape that settles into a dot. Press Escape to clear the field and return to the clock. Wallpapers can be images, GIFs or videos.

Watch it with a [live wallpaper](media/live.mp4?raw=true) or a [still image](media/vesper.mp4?raw=true). Both videos are 2560 × 1440.

![Vesper clock over a live dragon wallpaper](media/live.jpg)

![Vesper clock over a mountain fortress and two dragons](media/clock.png)

![Rumi signing in with animated password shapes](media/login.png)

The video and stills use a simulated account, a custom [wallpaper](https://wallhaven.cc/w/lydkg2), a live wallpaper from [WallpaperWaifu](https://wallpaperwaifu.com) and an illustrated avatar. The install includes a dusk landscape and uses account initials by default. The demo artwork appears only in the preview media.

## Controls

Session, keyboard, restart and power buttons sit along the bottom edge and scale with the screen. Their icons are drawn in QML and animate when you hover, focus or use them. Restart and power off ask for confirmation.

| Key | Action |
| --- | --- |
| Any character | Open the password field |
| Enter | Sign in, or choose the highlighted item |
| Tab | Move between controls |
| Up and Down | Move through the session or account list |
| Escape | Close a list or dialog, or return to the clock |

## Preview on Arch Linux

Vesper runs at boot and logout. Your desktop handles locking an existing session. Start with a working SDDM setup and a Qt 6 greeter.

```sh
sudo pacman -S --needed git sddm qt6-declarative qt6-virtualkeyboard
git clone https://github.com/maynkudu/vesper-sddm-theme.git
cd vesper-sddm-theme
QT_IM_MODULE=qtvirtualkeyboard sddm-greeter-qt6 --test-mode --theme "$PWD/theme"
```

Use dummy input in test mode. Check your session and account, then close the preview. Test mode cannot authenticate you.

For the preview typography and icons, install Space Grotesk and Material Symbols Rounded system-wide. The animated shapes use the M3Shapes QML module (qt6-m3shapes). Without it, or with software rendering, Vesper uses ordinary password dots and round buttons. The theme works without Caelestia.

## Install

From the cloned directory, run the installer and preview the installed copy. The installer copies only the theme files and leaves SDDM settings alone.

```sh
sudo ./install.sh
QT_IM_MODULE=qtvirtualkeyboard sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/vesper
```

When you're ready, create a new SDDM configuration file. The command refuses to replace an existing file.

```sh
sudo install -d /etc/sddm.conf.d
printf '[Theme]\nCurrent=vesper\n' | sudo sh -C -c 'cat > /etc/sddm.conf.d/99-vesper.conf'
```

Save your work and log out. If the previous theme still appears, check for a conflicting Current setting in /etc/sddm.conf or other configuration files. For the on-screen keyboard, set InputMethod=qtvirtualkeyboard in the General section of your SDDM configuration.

## Live wallpapers

Vesper plays MP4, M4V, MOV, MKV, WebM and AVI videos, plus animated GIF and WebP files. Playback is silent and loops. Videos need Qt Multimedia, while GIF and WebP files do not.

```sh
sudo pacman -S --needed qt6-multimedia qt6-multimedia-ffmpeg
sudoedit /usr/share/sddm/themes/vesper/theme.conf.user
```

```ini
[General]
Background=/usr/share/backgrounds/loop.mp4
Fallback=/usr/share/backgrounds/loop.png
```

The sddm user must be able to read both files, so keep them outside your home directory. Background also accepts a still image. A 1080p or 1440p H.264 file at 30 fps is a good choice, because the greeter decodes it for as long as the login screen is open.

Vesper draws a still first and fades in the live wallpaper once it has a frame. The still remains in these cases:

| Case | What you see |
| --- | --- |
| Missing, damaged or unsupported video | Fallback, or the dusk landscape if Fallback is empty |
| Qt Multimedia is not installed | Same as above. GIF and WebP files still play |
| Software rendering or ReducedMotion=true | Fallback, the first GIF frame, or the dusk landscape |
| Live=false | Same as above |

A partly damaged GIF can show its readable frames. With Caelestia sync on, Background and Fallback are ignored and the synced wallpaper is used.

## Optional Caelestia sync

Use one trusted desktop account per machine. Its exported wallpaper and colors are visible to everyone at login and readable locally in /var/lib/vesper. The exporter runs as your user. Only the theme directory and configuration require administrator access after initial setup.

```sh
sudo pacman -S --needed python ffmpeg imagemagick
sudo install -d -m 0755 -o "$(id -un)" -g "$(id -gn)" /var/lib/vesper
mkdir -p ~/.local/lib/vesper ~/.config/systemd/user
install -m 644 sync/export.py sync/still.sh sync/live.sh ~/.local/lib/vesper/
install -m 644 sync/vesper-sync.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now vesper-sync.service
sudoedit /usr/share/sddm/themes/vesper/theme.conf.user
```

Add these settings to the override file. Set ReducedMotion to true to skip transitions and use plain dots.

```ini
[General]
Sync=true
ReducedMotion=false
```

The exporter checks Caelestia's scheme and wallpaper every two seconds. SDDM reads the latest export when the greeter starts. GIFs and videos are exported twice, as a still PNG and as a silent H.264 loop limited to 2560 pixels wide, 30 fps and the first three minutes. If the still conversion fails, the previous still stays. If the loop conversion fails, Vesper shows the still. Long or 4K videos can take a few minutes to convert at low priority, and color changes wait until that finishes. To export stills only, append a space and `--no-live` to the ExecStart line in the service file.

To share your avatar too, append a space and `--avatar` to the ExecStart line in `~/.config/systemd/user/vesper-sync.service`. This publishes a copy of ~/.face and your local username to the shared directory. Reload and restart the service after changing the option.

```sh
systemctl --user daemon-reload
systemctl --user restart vesper-sync.service
journalctl --user -u vesper-sync.service -n 20
```

## Roll back

From a terminal or a text console such as Ctrl+Alt+F3, remove the configuration file you created. Leave the old theme installed until you have tested a real login.

```sh
sudo rm -f /etc/sddm.conf.d/99-vesper.conf
```

After switching back, remove the installed files if desired. Save any custom settings first.

```sh
systemctl --user disable --now vesper-sync.service
rm -f ~/.config/systemd/user/vesper-sync.service
systemctl --user daemon-reload
rm -f ~/.local/lib/vesper/export.py ~/.local/lib/vesper/still.sh ~/.local/lib/vesper/live.sh
sudo rm -rf /usr/share/sddm/themes/vesper /var/lib/vesper
```

## Credits

Built for [SDDM](https://github.com/sddm/sddm). The password motion is inspired by Caelestia's lock screen. Vesper is an independent theme. The original artists retain rights to their preview artwork.

## License

The code is under the [MIT license](LICENSE). The wallpapers and avatar shown in `media/` belong to their artists and are not covered by it.
