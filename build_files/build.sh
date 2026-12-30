#!/bin/bash
# Збірка власного образу (KDE).
# VARIANT=main — bazzite-nvidia-open, ігри й дім.
# VARIANT=net  — Fedora Kinoite, переносна діагностика мереж (steamos-image-net).
#   Not Bazzite: its kernel is signed with the ublue key, so on a foreign PC with Secure Boot
#   and no MOK enrolled GRUB fails with "bad shim signature" (seen 2026-12-29).
#   Fedora's shim trusts Fedora's own kernel. Never replace the kernel in this variant.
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
# Bazzite ships these, Kinoite does not.
if [[ "$VARIANT" == net ]]; then
    dnf5 install -y tailscale just
fi

### Служби
# Tailscale: вмикаємо демон. Вхід (tailscale up) робить власник.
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

# Внутрішні диски клієнта не чіпаємо. Kinoite сам їх не монтує (автомонтування було в Bazzite,
# CI перевіряє, що правил automount немає); решту закривають правила udev і polkit.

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

# plasma-setup (KDE first-run wizard) replaces the login screen when /etc/plasma-setup-done is missing,
# which is the case after `bootc switch` from Bazzite even though a user already exists (seen 2026-12-30).
# Masked: the installer or the previous system has already created the user.
systemctl mask plasma-setup.service

systemctl enable steamos-net-hostname.service
