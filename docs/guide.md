# NixOS + Hyprland

[← README](../README.md) · [Русский](#установка) · [English](#install)

### Установка

Нужна установленная NixOS (x86_64, загрузка UEFI) и обычный пользователь с `sudo`.

**1. Скачайте конфиг.** Именно в `~/nixos-config`: с этой папкой работают команды `update` и `rebuild`.

```bash
nix-shell -p git --run 'git clone https://github.com/redukeee-hse/nixos-config.git ~/nixos-config'
cd ~/nixos-config
```

**2. Выберите набор приложений.** Выполните одну из команд:

| Что нужно | Команда |
| --- | --- |
| Без приложений, которым нужен VPN | `./scripts/configure-local.sh --no-vpn-apps` |
| С ними (VPN должен быть включён во время сборки) | `./scripts/configure-local.sh --vpn-apps` |
| С ними и с ChatGPT | `./scripts/configure-local.sh --vpn-apps`, затем `sed -i '$s/^}/  chatgpt = true;\n}/' local/settings.nix` |

Без флага скрипт спросит сам. Он берёт имя пользователя, хост, часовой пояс, язык, раскладку и `stateVersion` из текущей системы и записывает их в `local/settings.nix`. Перед следующим шагом загляните в этот файл.

**3. Соберите систему и перезагрузитесь.**

```bash
./scripts/rebuild.sh
reboot
```

В SDDM выберите сессию Hyprland.

> [!TIP]
> Чтобы заставка сразу шла в родном разрешении, добавьте драйвер видеокарты в `boot.initrd.kernelModules` в `local/configuration.nix`: `"i915"` для Intel, `"amdgpu"` для AMD.

### Какие приложения ставятся

При обновлении nginx и PostgreSQL перестанут запускаться автоматически. Если они нужны, добавьте `services.nginx.enable = true;` и `services.postgresql.enable = true;` в `local/configuration.nix` до обновления. Для доступа к веб-серверу извне откройте нужные порты в файрволе.

| Набор | Приложения |
| --- | --- |
| **Всегда** | Zen Browser (с uBlock Origin), Telegram, VS Code, GitHub Desktop, kitty (с fish), Nautilus, Mission Center, OnlyOffice, LibreOffice, Pandoc, Zathura (PDF, DjVu, EPUB), Loupe (картинки), mpv, File Roller и архиваторы, Happ, AmneziaVPN, Docker, Postman |
| **`vpnApps = true`** | Spotify, Discord, Notion, Notion Calendar |
| **`chatgpt = true`** (нужен `vpnApps`) | ChatGPT Desktop |

Приложения из второй и третьей строки заблокированы в России или не скачиваются оттуда, поэтому по умолчанию выключены.

```bash
update --vpn-apps      # добавить (включите VPN)
update --no-vpn-apps   # убрать
```

ChatGPT включается и выключается строкой `chatgpt = true;` / `false;` в `local/settings.nix`, затем `rebuild`. OpenAI публикует только ссылку на последнюю версию, поэтому сразу после её выхода сборка может упасть с hash mismatch, пока конфиг не обновится. На это время выключите `chatgpt`.

**Свои приложения** добавляйте в `local/home.nix`, например `home.packages = with pkgs; [ obsidian ];`, затем `rebuild`.

### Каждый день

| Клавиши | Действие |
| --- | --- |
| `Super+Space` | Запуск: приложения, калькулятор, файлы, эмодзи (`Ctrl+Tab`) |
| `Super+Enter` / `Super+Tab` | Терминал |
| `Super+Q` | Плавающий терминал с компактным fastfetch |
| `Super+B` | Браузер Zen |
| `Super+F` | Файловый менеджер |
| `Super+V` | VS Code в папке текущего терминала |
| `Super+R` | Закрыть окно |
| `Super+M` | Развернуть окно |
| `Super+1…0` / `Super+Shift+1…0` | Перейти на рабочий стол / перенести туда окно |
| `Super+Shift+стрелки` | Переместить окно |
| `Super+←/→` | Изменить ширину окна |
| `Super+H` / `Super+Shift+H` | Скрытый рабочий стол / убрать туда окно |
| `Super+Y` | Spotify |
| `Super+,` / `Super+I` | Hub |
| `Super+C` | История буфера обмена |
| `Super+Shift+S` / `Super+Shift+C` | Захват экрана / пипетка |
| `Super+Alt+R` | Остановить запись экрана |
| `Super+Alt+D` | Голосовой ввод |
| `Super+W` / `Super+Ctrl+Space` | Выбор обоев |
| `Super+Shift+Space` | Светлая/тёмная тема |
| `Super+N` | Центр уведомлений |
| `Super+T` | Фоновые приложения (трей) |
| `Super+Esc` | Меню питания |
| `Super+AltGr+Esc` | Режим энергосбережения |
| `Print` / `Shift+Print` | Скриншот области / экрана в буфер |
| `Super+Print` / `Super+Shift+Print` | То же в `~/Pictures/Screenshots` |
| `Alt+Tab` | Следующее окно |

```bash
update               # скачать новую версию конфига, собрать и переключиться
update --no-switch   # только скачать; применить позже командой rebuild
rebuild              # применить изменения в local/
scripts/clean.sh     # оставить пять последних конфигураций и очистить Nix store
```

### Свои настройки

Чтобы повторить оформление со скриншотов, скопируйте [Orbit](wallpapers/orbit.png) в `~/Wallpapers/Pictures/Dark/` и выберите его через `Super+W`. Переключатель обновит палитру Hub, терминала и рамок окон.

Добавьте свои обои в `~/Wallpapers/Pictures/Dark` и `~/Wallpapers/Pictures/Light`. Нажмите `Super+W` для выбора. В Hub → Appearance можно переключить тему, включить док и настроить уведомления. По умолчанию блокировка Classic размывает текущие обои. Orbit добавляет часы и сведения о системе.

Для Huawei MateBook с кодеком SN6140 и тихими динамиками включите `huaweiAudio = true;` в `local/settings.nix`.

Всё личное хранится в `local/`. Git её игнорирует, а `update` не трогает. Примеры лежат в `local.example/`.

| Файл | Что в нём |
| --- | --- |
| `local/settings.nix` | Имя, хост, часовой пояс, язык, раскладка, `vpnApps`, `chatgpt`, `huaweiAudio` |
| `local/configuration.nix` | Свои опции NixOS: пакеты, драйверы, загрузчик (для systemd-boot или BIOS) |
| `local/home.nix` | Свои опции Home Manager |

После правки выполните `rebuild`. Файлы репозитория лучше не трогать: `update` сохранит такие правки патчем в `local/backups/` и вернёт файлы к исходному виду. Ваши коммиты он сохраняет и переносит поверх новой версии.

### Для разработки

Go 1.27 с golangci-lint, oapi-codegen и goose, Python 3.12, .NET SDK 8/10, Protobuf, gRPC, gcc, cmake, Docker (запускается при первой команде `docker`) и Postman. Сервисы ниже слушают только localhost и не стартуют при загрузке:

| Команды | Что запускают |
| --- | --- |
| `redis-up` / `redis-down` | Redis на `:6379` |
| `kafka-up` / `kafka-down` | Kafka (KRaft, один узел) на `:9092` |
| `obs-up` / `obs-down` | OpenTelemetry Collector `:22318`, Grafana `:22300`, Prometheus `:22909`, Jaeger `:22686`, Loki `:3100` |

`obs-env > .env` выводит переменные `OTEL_*` для приложения.

### Если что-то сломалось

Выберите предыдущую конфигурацию в меню загрузки или выполните:

```bash
sudo nixos-rebuild switch --rollback
```

<details>
<summary>Ставили конфиг до появления <code>update</code>?</summary>

Старый `configure-local.sh` вписывал ваши данные прямо в файлы репозитория. Один раз выполните:

```bash
cd ~/nixos-config
git fetch origin main
git show origin/main:scripts/update.sh > /tmp/nixos-update.sh
bash /tmp/nixos-update.sh
```

Скрипт перенесёт ваши настройки в `local/`, обновит конфиг и применит его. Дальше хватит `update`.
</details>

### Где что лежит

NixOS 26.05, `x86_64-linux`, flake-выход `nixosConfigurations.example`.

| Путь | Что там |
| --- | --- |
| `local/` | Ваши настройки (не в Git), шаблоны в `local.example/` |
| `hosts/example/` | Общая конфигурация хоста |
| `modules/system/` | Nix, загрузчик и Plymouth, сеть и VPN-клиенты, локаль, пользователь, команды `update` и `rebuild` |
| `modules/hardware/` | Звук (PipeWire), Bluetooth, питание, прошивки, звук Huawei MateBook |
| `modules/desktop/` | Hyprland, SDDM с темой SilentSDDM, шрифты |
| `modules/services/` | Docker, Happ, Redis и Kafka, стек наблюдаемости |
| `home/example/` | Home Manager: Hyprland, Waybar, Quickshell, eww, rofi, SwayNC, скрипты, приложения по умолчанию |
| `packages/` | Свои рецепты: ChatGPT, Happ, Postman, Jaeger, Go-инструменты |
| `scripts/` | `configure-local.sh`, `rebuild.sh`, `update.sh`, `clean.sh`; для правки самого конфига `update-all.sh` и `update-apps.py` |
| `tests/` | Тесты для скриптов (`python3 -m unittest discover tests`) |

Обычный `nixos-rebuild --flake .#example` не видит `local/`, потому что Git её игнорирует. Скрипты передают flake как `path:`, вручную это `sudo nixos-rebuild switch --flake path:.#example`.

---

### Install

You need an installed NixOS (x86_64, UEFI boot) and a regular user with `sudo`.

**1. Download the config.** Clone into `~/nixos-config` exactly: the `update` and `rebuild` commands use that folder.

```bash
nix-shell -p git --run 'git clone https://github.com/redukeee-hse/nixos-config.git ~/nixos-config'
cd ~/nixos-config
```

**2. Pick the app set.** Run one of these:

| You want | Command |
| --- | --- |
| No apps that need a VPN in Russia | `./scripts/configure-local.sh --no-vpn-apps` |
| With them (in Russia, keep a VPN on during the build) | `./scripts/configure-local.sh --vpn-apps` |
| With them and ChatGPT | `./scripts/configure-local.sh --vpn-apps`, then `sed -i '$s/^}/  chatgpt = true;\n}/' local/settings.nix` |

Outside Russia, just pick `--vpn-apps`. Without a flag the script asks. It reads your username, hostname, time zone, language, keyboard layout, and `stateVersion` from the running system and writes them to `local/settings.nix`. Check that file before the next step.

**3. Build and reboot.**

```bash
./scripts/rebuild.sh
reboot
```

Pick the Hyprland session in SDDM.

> [!TIP]
> For the splash to start at native resolution right away, add your GPU driver to `boot.initrd.kernelModules` in `local/configuration.nix`: `"i915"` for Intel, `"amdgpu"` for AMD.

### Which apps get installed

Upgrading disables nginx and PostgreSQL by default. To keep them, add `services.nginx.enable = true;` and `services.postgresql.enable = true;` to `local/configuration.nix` before updating. For external web access, allow the required ports in your firewall.

| Set | Apps |
| --- | --- |
| **Always** | Zen Browser (with uBlock Origin), Telegram, VS Code, GitHub Desktop, kitty (with fish), Nautilus, Mission Center, OnlyOffice, LibreOffice, Pandoc, Zathura (PDF, DjVu, EPUB), Loupe (images), mpv, File Roller and archivers, Happ, AmneziaVPN, Docker, Postman |
| **`vpnApps = true`** | Spotify, Discord, Notion, Notion Calendar |
| **`chatgpt = true`** (needs `vpnApps`) | ChatGPT Desktop |

The second and third rows are blocked in Russia or can't be downloaded from there, so they are off by default.

```bash
update --vpn-apps      # add them (turn the VPN on)
update --no-vpn-apps   # remove them
```

ChatGPT is switched with `chatgpt = true;` / `false;` in `local/settings.nix`, then `rebuild`. OpenAI only publishes a link to the latest release, so right after a new one the build can fail with a hash mismatch until the config catches up. Turn `chatgpt` off meanwhile.

**Your own apps** go into `local/home.nix`, e.g. `home.packages = with pkgs; [ obsidian ];`, then `rebuild`.

### Day to day

| Keys | Action |
| --- | --- |
| `Super+Space` | Launcher: apps, calculator, files, emoji (`Ctrl+Tab`) |
| `Super+Enter` / `Super+Tab` | Terminal |
| `Super+Q` | Floating terminal with compact fastfetch |
| `Super+B` | Zen browser |
| `Super+F` | File manager |
| `Super+V` | VS Code in the current terminal's folder |
| `Super+R` | Close window |
| `Super+M` | Maximize window |
| `Super+1…0` / `Super+Shift+1…0` | Go to workspace / move window there |
| `Super+Shift+arrows` | Move window |
| `Super+←/→` | Resize window width |
| `Super+H` / `Super+Shift+H` | Hidden workspace / move window there |
| `Super+Y` | Spotify |
| `Super+,` / `Super+I` | Hub |
| `Super+C` | Clipboard history |
| `Super+Shift+S` / `Super+Shift+C` | Capture / colour picker |
| `Super+Alt+R` | Stop screen recording |
| `Super+Alt+D` | Dictation |
| `Super+W` / `Super+Ctrl+Space` | Wallpaper picker |
| `Super+Shift+Space` | Light/dark mode |
| `Super+N` | Notification center |
| `Super+T` | Background apps (tray) |
| `Super+Esc` | Power menu |
| `Super+AltGr+Esc` | Power-saver mode |
| `Print` / `Shift+Print` | Screenshot of an area / the screen to the clipboard |
| `Super+Print` / `Super+Shift+Print` | Same, saved to `~/Pictures/Screenshots` |
| `Alt+Tab` | Next window |

```bash
update               # download the new config version, build, and switch
update --no-switch   # only download; apply later with rebuild
rebuild              # apply your edits to local/
scripts/clean.sh     # keep the last five generations and clean the Nix store
```

### Your own settings

To match the screenshots, copy [Orbit](wallpapers/orbit.png) into `~/Wallpapers/Pictures/Dark/` and select it with `Super+W`. The picker updates the colours in Hub, the terminal and window borders.

Put wallpapers in `~/Wallpapers/Pictures/Dark` and `~/Wallpapers/Pictures/Light`. Press `Super+W` to choose one. Open Hub → Appearance for theme, dock and notification settings. The default Classic lock screen blurs the wallpaper. Orbit adds a clock and system details.

For quiet speakers on a Huawei MateBook with the SN6140 codec, set `huaweiAudio = true;` in `local/settings.nix`.

Everything personal lives in `local/`, which Git ignores and `update` never touches. Examples are in `local.example/`.

| File | What it holds |
| --- | --- |
| `local/settings.nix` | Username, hostname, time zone, language, keyboard layout, `vpnApps`, `chatgpt`, `huaweiAudio` |
| `local/configuration.nix` | Your own NixOS options: packages, drivers, bootloader (for systemd-boot or BIOS) |
| `local/home.nix` | Your own Home Manager options |

Run `rebuild` after editing. Avoid editing tracked files: `update` saves such edits as a patch in `local/backups/` and reverts them. Your own commits are kept and replayed on top of the new version.

### For development

Go 1.27 with golangci-lint, oapi-codegen, and goose, Python 3.12, .NET SDK 8/10, Protobuf, gRPC, gcc, cmake, Docker (starts on the first `docker` command), and Postman. The services below listen on localhost only and don't start at boot:

| Commands | What they start |
| --- | --- |
| `redis-up` / `redis-down` | Redis on `:6379` |
| `kafka-up` / `kafka-down` | Kafka (KRaft, single node) on `:9092` |
| `obs-up` / `obs-down` | OpenTelemetry Collector `:22318`, Grafana `:22300`, Prometheus `:22909`, Jaeger `:22686`, Loki `:3100` |

`obs-env > .env` prints the `OTEL_*` variables for your app.

### If something breaks

Pick the previous generation in the boot menu, or run:

```bash
sudo nixos-rebuild switch --rollback
```

<details>
<summary>Installed before <code>update</code> existed?</summary>

The old `configure-local.sh` wrote your details straight into tracked files. Run this once:

```bash
cd ~/nixos-config
git fetch origin main
git show origin/main:scripts/update.sh > /tmp/nixos-update.sh
bash /tmp/nixos-update.sh
```

It moves your settings into `local/`, updates the config, and applies it. After that, `update` is all you need.
</details>

<a id="where-things-are"></a>

### Where things are

NixOS 26.05, `x86_64-linux`, flake output `nixosConfigurations.example`.

| Path | What's there |
| --- | --- |
| `local/` | Your settings (not in Git); templates in `local.example/` |
| `hosts/example/` | The shared host configuration |
| `modules/system/` | Nix, bootloader and Plymouth, networking and VPN clients, locale, the user account, the `update`/`rebuild` commands |
| `modules/hardware/` | Sound (PipeWire), Bluetooth, power management, firmware, Huawei MateBook audio |
| `modules/desktop/` | Hyprland, SDDM with the SilentSDDM theme, fonts |
| `modules/services/` | Docker, Happ, Redis and Kafka, the observability stack |
| `home/example/` | Home Manager: Hyprland, Waybar, Quickshell, eww, rofi, SwayNC, scripts, default apps |
| `packages/` | Own recipes: ChatGPT, Happ, Postman, Jaeger, Go tools |
| `scripts/` | `configure-local.sh`, `rebuild.sh`, `update.sh`, `clean.sh`; for working on the config itself, `update-all.sh` and `update-apps.py` |
| `tests/` | Tests for the scripts (`python3 -m unittest discover tests`) |

A plain `nixos-rebuild --flake .#example` can't see `local/` because Git ignores it. The scripts pass the flake as `path:`; by hand that is `sudo nixos-rebuild switch --flake path:.#example`.
