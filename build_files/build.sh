#!/bin/bash
# Збірка власного образу поверх Bazzite (KDE).
# VARIANT=main — bazzite-nvidia-open, ігри й дім.
# VARIANT=net  — bazzite без NVIDIA, переносна діагностика мереж (steamos-image-net).
# У шар образу — лише CLI-інструменти. GUI-програми — Flatpak: їх ставить служба
# при першому завантаженні за списками /usr/share/steamos-image/flatpaks.list і flatpaks.d/*.list.

set -ouex pipefail

VARIANT="${VARIANT:-main}"
case "$VARIANT" in
    main|net) ;;
    *) echo "Невідомий VARIANT=$VARIANT" >&2; exit 1 ;;
esac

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

[[ "$VARIANT" == net ]] || exit 0

### Варіант net: діагностика мереж
cp -avf "/ctx/system_files_net"/. /
chmod 0755 /usr/bin/diag-*

# Список інструментів заморожено планом конгресу (2026-12-10). flent тягне netperf і irtt.
NET_PKGS=(nmap iperf3 mtr fping tcpdump ethtool net-snmp-utils flent
          lldpd arp-scan iftop nethogs)
dnf5 install -y "${NET_PKGS[@]}"
printf '%s\n' "${NET_PKGS[@]}" > /usr/share/steamos-image/net-packages.list

# Внутрішні диски клієнта не чіпаємо: Bazzite сам автомонтує незнімні розділи
# (ublue-os-media-automount, від root, polkit його не зупиняє). Прибираємо й маскуємо.
if rpm -q ublue-os-media-automount-udev; then
    dnf5 remove -y ublue-os-media-automount-udev
fi
systemctl mask ublue-os-media-automount.service
# SteamOS rules from jupiter-hw-support mount every mmcblk* (internal eMMC on cheap laptops)
# and sd* labelled steamgames; the hwsupport script runs as root, so remove them.
rm -f /usr/lib/udev/rules.d/99-steamos-automount.rules /usr/lib/udev/rules.d/99-framework-steam-automount.rules

# RTC не пишемо: chrony з rtcsync вмикає 11-хвилинну синхронізацію ядра в RTC.
if [[ -f /etc/chrony.conf ]]; then
    sed -i -E 's/^\s*rtcsync/# rtcsync вимкнено (steamos-image-net: не писати RTC клієнта)/' /etc/chrony.conf
    # `! grep` would be ignored by set -e, hence the explicit check.
    if grep -qE '^\s*rtcsync' /etc/chrony.conf; then exit 1; fi
fi
# timesyncd теж вмикає синхронізацію ядра в RTC, тож він не потрібен поруч із chrony.
systemctl mask systemd-timesyncd.service

# Тиша в мережі клієнта: без mDNS-анонсів імені.
systemctl disable avahi-daemon.service avahi-daemon.socket || true

systemctl enable steamos-net-hostname.service
