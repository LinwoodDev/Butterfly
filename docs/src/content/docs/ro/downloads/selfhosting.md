---
title: Găzduire proprie
---

![Versiune stabilă](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versiune nocturnă](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Poți găzdui cu ușurință propriul server web Butterfly.

## Server simplu

Instalează Flutter și [Rust cu rustup](https://rustup.rs). Pregătește o singură dată
uneltele web, apoi compilează din rădăcina depozitului. Flutter include în versiunea finală
analizorul OneNote generat în `app/web/pkg`.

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

Servește fișierele din `app/build/web` și trimite `index.html` când niciun fișier nu
corespunde adresei URL. Astfel, utilizatorii pot deschide și reîncărca linkuri directe precum `/embed`
și `/local/...`. Pentru versiunile Wasm, servește `.mjs` ca `application/javascript` și
`.wasm` ca `application/wasm`.

## Docker

### Docker Hub

Poți descărca cea mai recentă versiune a imaginii din Docker Hub folosind:

```bash
docker pull linwooddev/butterfly
```

Etichetele sunt:

- `:latest` corespunde stării curente a ramurii main
- `:dev` corespunde stării curente a ramurii develop
- `:stable` este cea mai recentă versiune stabilă (la fel ca eticheta Git)
- `:nightly` este cea mai recentă versiune nightly (la fel ca eticheta Git)
- Etichetele care încep cu `:v` corespund versiunilor lansate

Pornește serverul cu `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilare din surse

Clonează depozitul și rulează `docker build -t linwood-butterfly .` din rădăcina lui.
Pornește serverul cu `docker run -p 8080:80 -d linwood-butterfly`.
