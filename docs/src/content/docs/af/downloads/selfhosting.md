---
title: Selfhuisvesting
---

![Stabiele weergawe](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nagweergawe](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Dit is baie maklik om jou eie Butterfly-webbediener te bedryf.

## Eenvoudige bediener

Installeer Flutter en [Rust met rustup](https://rustup.rs). Berei die webnutsgoed
een keer voor en bou dan vanuit die wortelgids van die repositorium. Flutter kopieer die gegenereerde
OneNote-ontleder uit `app/web/pkg` na die vrystelling.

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

Bedien lêers uit `app/build/web` en gebruik `index.html` wanneer geen lêer
met die URL ooreenstem nie. So kan gebruikers direkte skakels soos `/embed`
en `/local/...` oopmaak en herlaai. Vir Wasm-weergawes, bedien `.mjs` as `application/javascript` en
`.wasm` as `application/wasm`.

## Docker

### Docker Hub

Haal die jongste weergawe van die beeld van Docker Hub af met:

```bash
docker pull linwooddev/butterfly
```

Die etikette is:

- `:latest` is die huidige main-tak
- `:dev` is die huidige develop-tak
- `:stable` is die jongste stabiele vrystelling (soos die Git-etiket)
- `:nightly` is die jongste nagtelike vrystelling (soos die Git-etiket)
- Etikette wat met `:v` begin, dui vrystellings aan

Begin die bediener met `docker run -p 8080:80 -d linwooddev/butterfly`.

### Bou dit self

Kloon die repositorium en voer `docker build -t linwood-butterfly .` uit die wortelgids daarvan uit.
Begin die bediener met `docker run -p 8080:80 -d linwood-butterfly`.
