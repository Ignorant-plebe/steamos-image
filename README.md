# steamos-image

Власний образ на базі [Bazzite](https://bazzite.gg/) (KDE, NVIDIA open), зібраний з [ublue-os/image-template](https://github.com/ublue-os/image-template).

## Що додано до Bazzite
- **Пакети в образі:** `gh`, `nodejs`, `npm`. `git` і `python3` уже є в базі.
- **Служби:**
  - `tailscaled` увімкнено;
  - Flatpak-програми ставляться при першому завантаженні;
  - Claude Code ставиться для кожного користувача при першому вході.
- **Flatpak** (список у `system_files/usr/share/steamos-image/flatpaks.list`): Brave, Discord, Telegram, Blender, Czkawka.
- **Розкладки:** `us,ua`, перемикання Alt+Shift.

Секретів, входів і ключів в образі немає.

## Встановлення
- **ISO:** запустити вручну workflow *Build disk images* (Actions) і завантажити артефакт.
- **Перехід з наявного Bazzite:**
  ```
  sudo bootc switch ghcr.io/ignorant-plebe/steamos-image:latest
  ```
- **Secure Boot:** як у Bazzite, `ujust enroll-secure-boot-key`.

## Перевірка підпису
```
cosign verify --key cosign.pub ghcr.io/ignorant-plebe/steamos-image
```
