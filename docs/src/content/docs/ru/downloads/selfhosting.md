---
title: Самостоятельно развернуть у себя
---

![Версия стабильной сборки](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Версия ночной сборки](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Запустить собственный веб-сервер Butterfly очень просто.

## Простой сервер

Установите Flutter и [Rust с помощью rustup](https://rustup.rs). Один раз подготовьте инструменты для веб-версии, затем запустите сборку из корня репозитория. Flutter копирует сгенерированный парсер OneNote из `app/web/pkg` в релизную сборку.

```bash
rustup target add wasm32-unknown-unknown
cargo install wasm-pack --version 0.15.0 --locked
dart pub get -C tools
cd app
flutter pub get
dart ../tools/build_onenote_web.dart
dart ../tools/build_onnx_web.dart
flutter build web --no-pub --wasm --no-deprecated-js-interop --release --no-web-resources-cdn
dart ../tools/build_web_service_worker.dart
```

Раздавайте файлы из `app/build/web`. Если URL не соответствует ни одному файлу, возвращайте `index.html`. Так пользователи смогут открывать и перезагружать прямые ссылки, например `/embed` и `/local/...`. Для сборок Wasm отдавайте `.mjs` с типом `application/javascript`, а `.wasm` — с типом `application/wasm`.

## Docker

### Docker Hub

Чтобы скачать последнюю версию образа из Docker Hub, выполните следующую команду.

```bash
docker pull linwooddev/butterfly
```

Доступны следующие теги.

- `:latest` соответствует текущему состоянию ветки main
- `:dev` соответствует текущему состоянию ветки develop
- `:stable` — последняя стабильная сборка, как и одноимённый тег Git
- `:nightly` — последняя ночная сборка, как и одноимённый тег Git
- Теги, начинающиеся с `:v`, обозначают выпуски

Запустите сервер командой `docker run -p 8080:80 -d linwooddev/butterfly`.

### Самостоятельная сборка

Клонируйте репозиторий и выполните `docker build -t linwood-butterfly .` в его корневом каталоге.
Запустите сервер командой `docker run -p 8080:80 -d linwood-butterfly`.
