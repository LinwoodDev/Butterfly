---
title: Розміщення на власному сервері
---

![Стабільна версія](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Нічна збірка](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Власний вебсервер Butterfly налаштувати дуже просто.

## Простий сервер

Установіть Flutter і [Rust за допомогою rustup](https://rustup.rs). Один раз підготуйте засоби для
вебверсії, а потім виконайте збирання з кореневого каталогу репозиторію. Flutter копіює згенерований
парсер OneNote із `app/web/pkg` до випуску.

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

Обслуговуйте файли з `app/build/web` і повертайте `index.html`, якщо жоден файл
не відповідає URL-адресі. Тоді користувачі зможуть відкривати й перезавантажувати прямі посилання на кшталт `/embed`
і `/local/...`. Для збірок Wasm віддавайте `.mjs` як `application/javascript` і
`.wasm` як `application/wasm`.

## Docker

### Docker Hub

Завантажити останню версію образу з Docker Hub можна так:

```bash
docker pull linwooddev/butterfly
```

Доступні теги:

- `:latest` — поточний стан гілки main
- `:dev` — поточний стан гілки develop
- `:stable` — останній стабільний випуск (як і тег Git)
- `:nightly` — остання нічна збірка (як і тег Git)
- Теги, що починаються з `:v`, позначають випуски

Запустіть сервер командою `docker run -p 8080:80 -d linwooddev/butterfly`.

### Самостійне збирання

Клонуйте репозиторій і виконайте `docker build -t linwood-butterfly .` з його кореневого каталогу.
Запустіть сервер командою `docker run -p 8080:80 -d linwood-butterfly`.
