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

## Встановлення
- **ISO наразі не збирається.** Шлях anaconda-iso у bootc-image-builder зламаний для похідних образів Bazzite ([osbuild/image-builder#2866](https://github.com/osbuild/image-builder/issues/2866), [ublue-os/image-template#229](https://github.com/ublue-os/image-template/issues/229)). Поки що: поставити офіційний ISO Bazzite (Desktop, NVIDIA, KDE) і перейти на цей образ командою нижче.
- **Перехід з наявного Bazzite** (після цього — перезавантаження):
  ```
  sudo bootc switch ghcr.io/ignorant-plebe/steamos-image:latest
  ```
- **Secure Boot:** як у Bazzite, `ujust enroll-secure-boot-key`.

## Перевірка підпису
```
cosign verify --key cosign.pub ghcr.io/ignorant-plebe/steamos-image
```
