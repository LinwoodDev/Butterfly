---
title: Egen hosting
---

![Stabil version](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Natlig version](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Det er nemt at køre sin egen webserver til Butterfly.

## Simpel server

Installér Flutter og [Rust med rustup](https://rustup.rs). Klargør webværktøjerne én gang, og byg derefter fra roden af kodelageret. Flutter kopierer den genererede OneNote-parser fra `app/web/pkg` til udgivelsen.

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

Servér filer fra `app/build/web`, og returnér `index.html`, når ingen fil svarer til URL’en. Det gør det muligt at åbne og genindlæse direkte links som `/embed` og `/local/...`. Til Wasm skal `.mjs` leveres som `application/javascript` og `.wasm` som `application/wasm`.

## Docker

### Docker Hub

Hent det nyeste image fra Docker Hub med følgende kommando.

```bash
docker pull linwooddev/butterfly
```

Følgende tags er tilgængelige.

- `:latest` er den aktuelle main-gren
- `:dev` er den aktuelle develop-gren
- `:stable` er den nyeste stabile udgave, ligesom det tilsvarende Git-tag
- `:nightly` er den nyeste natlige udgave, ligesom det tilsvarende Git-tag
- Tags, der starter med `:v`, er udgivelser

Start serveren med `docker run -p 8080:80 -d linwooddev/butterfly`.

### Byg selv

Klon kodelageret, og kør `docker build -t linwood-butterfly .` fra roden.
Start serveren med `docker run -p 8080:80 -d linwood-butterfly`.
