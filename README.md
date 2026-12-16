<p align="center">
  <img src="assets/icon.svg" width="96" height="96" alt="IKELOS" />
</p>

<h1 align="center">IKELOS</h1>

<p align="center">
  Прокси-клиент с подписками, локальным SOCKS5 и автоматическим переключением на резерв.
</p>

<p align="center">
  <a href="https://github.com/tupical/ikelos/releases/latest"><img src="https://img.shields.io/github/v/release/tupical/ikelos?label=stable&amp;style=flat-square&amp;color=0891b2" alt="Стабильный выпуск" /></a>
  <a href="https://github.com/tupical/ikelos/releases/tag/0.1.18-dev.4"><img src="https://img.shields.io/badge/dev-0.1.18--dev.4-536dec?style=flat-square" alt="Версия для тестирования 0.1.18-dev.4" /></a>
  <img src="https://img.shields.io/badge/Windows%20%C2%B7%20Linux%20%C2%B7%20macOS-111b33?style=flat-square" alt="Windows, Linux, macOS" />
</p>

## Скачать

Для повседневной работы выберите **stable**. В **dev** можно попробовать новый интерфейс GPUI, статистику подписок и интеграцию с Webshare.

| Система | [Stable](https://github.com/tupical/ikelos/releases/latest) | [Dev](https://github.com/tupical/ikelos/releases/tag/0.1.18-dev.4) |
| --- | --- | --- |
| Windows x64 | [Установщик с VPN](https://github.com/tupical/ikelos/releases/latest/download/IKELOS-VPN-Windows-x64.msi) · [ZIP](https://github.com/tupical/ikelos/releases/latest/download/IKELOS-Windows-x64.zip) | [ZIP с GPUI](https://github.com/tupical/ikelos/releases/download/0.1.18-dev.4/IKELOS-Windows-x64.zip) |
| Linux x86_64 | [Терминал](https://github.com/tupical/ikelos/releases/latest/download/IKELOS-Linux-x86_64.tar.gz) | [GPUI и терминал](https://github.com/tupical/ikelos/releases/download/0.1.18-dev.4/IKELOS-Linux-x86_64.tar.gz) |
| macOS · Apple silicon | [IKELOS.app](https://github.com/tupical/ikelos/releases/latest/download/IKELOS-macOS-arm64.zip) | — |

## Быстрый старт

1. Распакуйте архив целиком. В Windows откройте `IKELOS.exe` для stable или `ikelos-gui.exe` для dev. На macOS запустите `IKELOS.app`. В Linux dev используйте `./ikelos-gui` или `./start.sh`.
2. Добавьте адрес прокси или ссылку на подписку. Активируйте основной узел, затем один или несколько резервных.
3. В настройках приложения укажите SOCKS5 `127.0.0.1:1080` и включите разрешение имён через прокси. Для системного VPN в Windows используйте установщик stable.

### Windows · PowerShell

**Stable** устанавливает MSI при необходимости и открывает терминал.

```powershell
irm https://raw.githubusercontent.com/tupical/ikelos/stable/ikelos.ps1 | iex
```

**Dev** загружает переносимую сборку и открывает окно GPUI. После закрытия окна скрипт удаляет временные файлы программы, а профили остаются.

```powershell
irm https://raw.githubusercontent.com/tupical/ikelos/dev/ikelos.ps1 | iex
```

### Linux и macOS · Терминал

```sh
curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/stable/ikelos.sh | sh
```

В Linux для запуска dev замените `stable` на `dev`. Если архив stable уже скачан, сохраните [скрипт stable](https://raw.githubusercontent.com/tupical/ikelos/stable/ikelos.sh) рядом с ним и выполните `sh ikelos.sh --archive ./IKELOS-Linux-x86_64.tar.gz`. Скрипт проверит SHA-256 и откроет терминал. В терминале **A** добавляет профиль, **Enter** переключает его, **Q** завершает сеанс.

## Где хранятся профили

**Stable и dev с версии 0.1.18-dev.3 используют общие профили и подписки** у одного пользователя на одном компьютере. Изменения и удаления видны в обоих каналах. Одновременно можно открыть только один сеанс.

В Windows закройте первый клиент через **Выход** в меню значка IKELOS в трее или нажмите **Q** в терминале. В окне dev нажмите **Повторить запуск** или **Ctrl+R**. В Linux после закрытия окна выполните `./start.sh ctl quit`.

| Система | Каталог данных |
| --- | --- |
| Windows · ZIP, MSI и PowerShell | `%LOCALAPPDATA%\IKELOS` · профили защищены DPAPI |
| Linux · скрипт и архив | `~/.config/ikelos-public/ikelos` или `$XDG_CONFIG_HOME/ikelos-public/ikelos` |
| macOS · приложение и скрипт | `~/.ikelos-desktop/ikelos` |

При первом запуске dev добавляет профили из старых каталогов dev. При совпадении подписок сохраняется версия stable. Старые файлы остаются на месте. Модули Linux проверяются отдельными ключами для каждого канала. После импорта профиля для GPUI можно установить его модули командой `./start.sh install-modules 1`, заменив 1 номером профиля.

[История выпусков](https://github.com/tupical/ikelos/releases) · [SHA-256 stable](https://github.com/tupical/ikelos/releases/latest/download/SHA256SUMS) · [SHA-256 dev](https://github.com/tupical/ikelos/releases/download/0.1.18-dev.4/SHA256SUMS)
