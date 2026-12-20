# Vesper SDDM Theme

A Qt 6 login screen for SDDM with optional [Caelestia](https://github.com/caelestia-dots/shell) sync. Start typing to move the clock up and reveal the password field. Each keystroke appears as a shape that settles into a dot. Press Escape to clear the field and return to the clock.

[Watch the 2560 × 1440 demo](media/vesper.mp4?raw=true)

![Vesper clock over a mountain fortress and two dragons](media/clock.png)

![Rumi signing in with animated password shapes](media/login.png)

The video and stills use a simulated account, a custom [wallpaper](https://wallhaven.cc/w/lydkg2) and an illustrated avatar. The install includes a dusk landscape and uses account initials by default. The demo artwork appears only in the preview media.

## Preview on Arch Linux

Vesper runs at boot and logout. Your desktop handles locking an existing session. Start with a working SDDM setup and a Qt 6 greeter.

```sh
sudo pacman -S --needed git sddm qt6-declarative qt6-virtualkeyboard
git clone https://github.com/maynkudu/vesper-sddm-theme.git
cd vesper-sddm-theme
QT_IM_MODULE=qtvirtualkeyboard sddm-greeter-qt6 --test-mode --theme "$PWD/theme"
```

Use dummy input in test mode. Check your session and account, then close the preview. Test mode cannot authenticate you.

For the preview typography and icons, install Space Grotesk and Material Symbols Rounded system-wide. The animated shapes use the M3Shapes QML module (qt6-m3shapes). Without it, or with software rendering, Vesper uses ordinary password dots. The theme works without Caelestia.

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

## Optional Caelestia sync

Use one trusted desktop account per machine. Its exported wallpaper and colors are visible to everyone at login and readable locally in /var/lib/vesper. The exporter runs as your user. Only the theme directory and configuration require administrator access after initial setup.

```sh
sudo pacman -S --needed python ffmpeg imagemagick
sudo install -d -m 0755 -o "$(id -un)" -g "$(id -gn)" /var/lib/vesper
mkdir -p ~/.local/lib/vesper ~/.config/systemd/user
install -m 644 sync/export.py sync/still.sh ~/.local/lib/vesper/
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

The exporter checks Caelestia's scheme and wallpaper every two seconds. SDDM reads the latest export when the greeter starts. GIFs and videos become a static PNG. Live playback is unsupported. A failed conversion leaves the last successful still in place.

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
rm -f ~/.local/lib/vesper/export.py ~/.local/lib/vesper/still.sh
sudo rm -rf /usr/share/sddm/themes/vesper /var/lib/vesper
```

## Credits

Built for [SDDM](https://github.com/sddm/sddm). The password motion is inspired by Caelestia's lock screen. Vesper is an independent theme. The original artists retain rights to their preview artwork.
