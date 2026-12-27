---
title: Zelf hosten
---

![Stabiele versie](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nachtelijke versie](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Je kunt heel eenvoudig je eigen Butterfly-webserver hosten.

## Eenvoudige server

Installeer Flutter en [Rust met rustup](https://rustup.rs). Bereid de webhulpmiddelen één keer voor en bouw daarna vanuit de hoofdmap van de repository. Flutter kopieert de gegenereerde OneNote-parser uit `app/web/pkg` naar de release.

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

Bied bestanden uit `app/build/web` aan en gebruik `index.html` als er geen bestand bij de URL past. Zo kun je directe links zoals `/embed` en `/local/...` openen en opnieuw laden. Bied bij Wasm-builds `.mjs` aan als `application/javascript` en `.wasm` als `application/wasm`.

## Docker

### Docker Hub

Met de volgende opdracht haal je de nieuwste versie van de image op uit Docker Hub.

```bash
docker pull linwooddev/butterfly
```

Beschikbare tags

- `:latest` is de huidige hoofdbranch
- `:dev` is de huidige ontwikkelbranch
- `:stable` is de nieuwste stabiele versie, net als de Git-tag
- `:nightly` is de nieuwste nachtelijke versie, net als de Git-tag
- Tags die met `:v` beginnen zijn uitgebrachte versies

Start de server met `docker run -p 8080:80 -d linwooddev/butterfly`.

### Zelf compileren

Kloon de repository en voer in de hoofdmap `docker build -t linwood-butterfly .` uit.
Start de server met `docker run -p 8080:80 -d linwood-butterfly`.
