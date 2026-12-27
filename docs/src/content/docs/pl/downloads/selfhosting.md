---
title: Własny serwer
---

![Wersja stabilna](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nightly](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Uruchomienie własnego serwera WWW dla aplikacji Butterfly jest bardzo proste.

## Prosty serwer

Zainstaluj Fluttera i [Rust za pomocą rustup](https://rustup.rs). Przygotuj narzędzia internetowe tylko raz, a następnie uruchom kompilację z katalogu głównego repozytorium. Flutter kopiuje wygenerowany parser OneNote z `app/web/pkg` do wydania.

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

Udostępniaj pliki z `app/build/web` i zwracaj `index.html`, gdy żaden plik nie pasuje do adresu URL. Pozwala to otwierać i ponownie wczytywać bezpośrednie odnośniki, takie jak `/embed` i `/local/...`. W kompilacjach Wasm udostępniaj `.mjs` jako `application/javascript` i `.wasm` jako `application/wasm`.

## Docker

### Dockerhub

Możesz ściągnąć najnowszą wersję obrazu z Dockerhub za pomocą:

```bash
docker pull linwooddev/butterfly
```

Tagi są następujące:

- `:latest` to bieżąca główna gałąź
- `:dev` to bieżąca gałąź rozwoju
- `:stable` jest najnowszym stabilnym wydaniem (podobnie jak tag git)
- `:nightly` jest najnowszym wydaniem nightly (podobnie jak tag git)
- Tagi zaczynające się od `:v` są wydaniami

Uruchom serwer używając `docker run -p 8080:80 -d linwooddev/butterfly`.

### Samodzielna kompilacja

Sklonuj repozytorium i uruchom `docker build -t linwood-butterfly .` w jego katalogu głównym.
Uruchom serwer za pomocą: `docker run -p 8080:80 -d linwood-butterfly`.
