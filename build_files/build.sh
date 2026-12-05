#!/bin/bash
# Збірка власного образу поверх bazzite-nvidia-open (KDE).
# У шар образу — лише CLI-інструменти. GUI-програми — Flatpak: їх ставить служба
# при першому завантаженні за списком /usr/share/steamos-image/flatpaks.list.

set -ouex pipefail

# Файли системи (служби, налаштування за замовчуванням)
cp -avf "/ctx/system_files"/. /
chmod 0755 /usr/libexec/steamos-image-flatpaks

### Пакети в образі
# gh — GitHub CLI, nodejs/npm — для інструментів розробки. git і python3 вже є в базі.
dnf5 install -y gh nodejs npm

### Служби
# Tailscale вже є в Bazzite: вмикаємо демон. Вхід (tailscale up) робить власник.
systemctl enable tailscaled.service
# Flatpak-програми при першому завантаженні й після зміни списку.
systemctl enable steamos-image-flatpaks.service
# Claude Code: рідний інсталятор у ~/.local для кожного користувача при першому вході.
systemctl --global enable claude-code-install.service
