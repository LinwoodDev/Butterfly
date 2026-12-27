---
title: Egen drift
---

![Stabil version](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nattlig version](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Det är enkelt att köra en egen webbserver för Butterfly.

## Enkel server

Installera Flutter och [Rust med rustup](https://rustup.rs). Förbered webbverktygen en gång och bygg sedan från kodförrådets rot. Flutter kopierar den genererade OneNote-parsern från `app/web/pkg` till utgåvan.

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

Servera filer från `app/build/web` och returnera `index.html` om ingen fil matchar webbadressen. Då kan användarna öppna och läsa in direktlänkar som `/embed` och `/local/...` på nytt. För Wasm-byggen ska `.mjs` levereras som `application/javascript` och `.wasm` som `application/wasm`.

## Docker

### Docker Hub

Hämta den senaste avbildningen från Docker Hub med följande kommando.

```bash
docker pull linwooddev/butterfly
```

Följande taggar finns.

- `:latest` är den aktuella main-grenen
- `:dev` är den aktuella develop-grenen
- `:stable` är den senaste stabila utgåvan, precis som motsvarande Git-tagg
- `:nightly` är den senaste nattliga utgåvan, precis som motsvarande Git-tagg
- Taggar som börjar med `:v` är utgåvor

Starta servern med `docker run -p 8080:80 -d linwooddev/butterfly`.

### Bygg själv

Klona kodförrådet och kör `docker build -t linwood-butterfly .` från rotkatalogen.
Starta servern med `docker run -p 8080:80 -d linwood-butterfly`.
