---
title: Sopstveni server
---

![Stabilna verzija](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Noćna verzija](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Veoma je lako postaviti sopstveni veb-server za Butterfly.

## Jednostavan server

Instalirajte Flutter i [Rust pomoću alata rustup](https://rustup.rs). Jednom pripremite alate
za veb, a zatim pokrenite izgradnju iz korena repozitorijuma. Flutter kopira generisani
OneNote parser iz `app/web/pkg` u izdanje.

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

Poslužujte datoteke iz `app/build/web` i vratite `index.html` ako nijedna datoteka
ne odgovara URL-u. Tako korisnici mogu otvarati i ponovo učitavati direktne veze kao što su `/embed`
i `/local/...`. Za Wasm izdanja poslužujte `.mjs` kao `application/javascript`, a
`.wasm` kao `application/wasm`.

## Docker

### Docker Hub

Najnoviju verziju slike možete preuzeti sa Docker Hub-a pomoću sledeće komande:

```bash
docker pull linwooddev/butterfly
```

Oznake su:

- `:latest` predstavlja trenutno stanje grane main
- `:dev` predstavlja trenutno stanje grane develop
- `:stable` je najnovije stabilno izdanje (kao istoimena Git oznaka)
- `:nightly` je najnovije noćno izdanje (kao istoimena Git oznaka)
- Oznake koje počinju sa `:v` predstavljaju izdanja

Pokrenite server pomoću komande `docker run -p 8080:80 -d linwooddev/butterfly`.

### Samostalno kompajliranje

Klonirajte repozitorijum i pokrenite `docker build -t linwood-butterfly .` iz njegovog korena.
Pokrenite server pomoću komande `docker run -p 8080:80 -d linwood-butterfly`.
