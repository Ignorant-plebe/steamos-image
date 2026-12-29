# steamos-image

Власний образ на базі [Bazzite](https://bazzite.gg/) (KDE, NVIDIA open), зібраний з [ublue-os/image-template](https://github.com/ublue-os/image-template).

## Що додано до Bazzite
- **Пакети в образі:** `gh`, `nodejs`, `npm`. `git` і `python3` уже є в базі.
- **Служби:**
  - `tailscaled` увімкнено;
  - Flatpak-програми ставляться при першому завантаженні;
  - Claude Code ставиться для кожного користувача при першому вході.
- **Flatpak** (список у `system_files/usr/share/steamos-image/flatpaks.list`): Brave, Discord, Telegram, Blender, Czkawka.
- **Розкладки:** `us,ua`, перемикання Alt+Shift (системне значення KDE в `/etc/xdg/kxkbrc`).

Секретів, входів і ключів в образі немає.

## Варіант `steamos-image-net`
Той самий набір на [Fedora Kinoite](https://fedoraproject.org/atomic-desktops/kinoite/) 45, а не на Bazzite. Для переносного SSD, з яким діагностують мережі (запуск через F12 на чужому ПК).
- **Чому не Bazzite:** її ядро підписане ключем ublue, і з Secure Boot без доданого MOK воно не стартує («bad shim signature»). Ядро Fedora підписане ключем, якому довіряє shim. CI перевіряє підпис ядра.
- **Мережевий набір:** nmap, iperf3, mtr, fping, tcpdump, ethtool, net-snmp-utils, flent (з netperf), lldpd, arp-scan, iftop, nethogs. Flatpak: Wireshark, WinBox.
- **Робочий шар:**
  - внутрішні диски не автомонтуються: правила udev і polkit;
  - RTC не пишеться (chrony без `rtcsync`);
  - журнал лише в RAM;
  - ім'я хоста `netdiag`, без LLMNR/mDNS.
- **Команди:**
  - `diag-session start|end` — тека клієнта в tmpfs, Claude з `CLAUDE_CONFIG_DIR` там само; у кінці прибирає свої записи NVRAM і нові з'єднання NM;
  - `diag-measure on|off` — режим виміру;
  - `diag-survey`, `diag-mikrotik` — збір даних.
- **У теці сесії:** `just survey`, `just iperf`, `just flent`, `just mikrotik`; runbook — `CLAUDE.md`.

```
sudo bootc switch ghcr.io/ignorant-plebe/steamos-image-net:latest
```

## Встановлення
- **ISO наразі не збирається.** Шлях anaconda-iso у bootc-image-builder зламаний для похідних образів Bazzite ([osbuild/image-builder#2866](https://github.com/osbuild/image-builder/issues/2866), [ublue-os/image-template#229](https://github.com/ublue-os/image-template/issues/229)). Поки що: поставити офіційний ISO Bazzite (Desktop, NVIDIA, KDE) і перейти на цей образ командою нижче.
- **Перехід з наявного Bazzite** (після цього — перезавантаження):
  ```
  sudo bootc switch ghcr.io/ignorant-plebe/steamos-image:latest
  ```
- **Secure Boot** (`steamos-image`): як у Bazzite, `ujust enroll-secure-boot-key`. Для `steamos-image-net` ключ не потрібен.

## Перевірка підпису
```
cosign verify --key cosign.pub ghcr.io/ignorant-plebe/steamos-image
```
