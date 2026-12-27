---
title: Hosting autonomo
---

![Versione stabile](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versione notturna](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

È facile ospitare un server web di Butterfly sul proprio sistema.

## Server semplice

Installa Flutter e [Rust con rustup](https://rustup.rs). Prepara una volta gli strumenti web, poi compila dalla radice del repository. Flutter copia il parser di OneNote generato in `app/web/pkg` nella versione distribuita.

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

Servi i file da `app/build/web` e restituisci `index.html` se nessun file corrisponde all’URL. In questo modo gli utenti possono aprire e ricaricare collegamenti diretti come `/embed` e `/local/...`. Per le build Wasm, servi i file `.mjs` come `application/javascript` e i file `.wasm` come `application/wasm`.

## Docker

### Docker Hub

Il comando seguente scarica l’ultima versione dell’immagine da Docker Hub.

```bash
docker pull linwooddev/butterfly
```

Tag disponibili

- `:latest` corrisponde al ramo principale attuale
- `:dev` corrisponde al ramo di sviluppo attuale
- `:stable` indica l’ultima versione stabile, come il tag Git
- `:nightly` indica l’ultima versione notturna, come il tag Git
- I tag che iniziano con `:v` indicano le versioni pubblicate

Avvia il server con `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilazione dai sorgenti

Clona il repository ed esegui `docker build -t linwood-butterfly .` dalla cartella principale.
Avvia il server con `docker run -p 8080:80 -d linwood-butterfly`.
