---
title: Egen drift
---

![Stabil versjon](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nattlig versjon](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Det er enkelt å kjøre en egen webserver for Butterfly.

## Enkel server

Installer Flutter og [Rust med rustup](https://rustup.rs). Klargjør verktøyene for
nett én gang, og bygg deretter fra rotmappen i kodelageret. Flutter kopierer den genererte
OneNote-parseren fra `app/web/pkg` til utgivelsen.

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

Server filer fra `app/build/web` og bruk `index.html` når ingen fil
samsvarer med URL-en. Da kan brukere åpne og laste inn direktelenker som `/embed`
og `/local/...` på nytt. For Wasm-bygg skal `.mjs` serveres som `application/javascript` og
`.wasm` som `application/wasm`.

## Docker

### Docker Hub

Du kan hente nyeste versjon av Docker-avbildningen fra Docker Hub med:

```bash
docker pull linwooddev/butterfly
```

Følgende tagger er tilgjengelige:

- `:latest` er gjeldende main-gren
- `:dev` er gjeldende develop-gren
- `:stable` er nyeste stabile utgave (som Git-taggen)
- `:nightly` er nyeste nattlige utgave (som Git-taggen)
- Tagger som starter med `:v`, er utgivelser

Start serveren med `docker run -p 8080:80 -d linwooddev/butterfly`.

### Bygg selv

Klon kodelageret og kjør `docker build -t linwood-butterfly .` fra rotmappen.
Start serveren med `docker run -p 8080:80 -d linwood-butterfly`.
