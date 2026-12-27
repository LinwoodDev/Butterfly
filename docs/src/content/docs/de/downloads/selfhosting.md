---
title: Selbst hosten
---

![Stabile Release-Version](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nightly-Release-Version](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Sie können ganz einfach einen eigenen Webserver für Butterfly betreiben.

## Einfacher Server

Installieren Sie Flutter und [Rust mit rustup](https://rustup.rs). Bereiten Sie die Web-Werkzeuge einmalig vor und starten Sie den Build dann im Stammverzeichnis des Repositorys. Flutter kopiert den generierten OneNote-Parser aus `app/web/pkg` in die Release-Version.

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

Stellen Sie die Dateien aus `app/build/web` bereit. Wenn keine Datei zur URL passt, liefern Sie `index.html` aus. So lassen sich Direktlinks wie `/embed` und `/local/...` öffnen und neu laden. Stellen Sie bei Wasm-Builds `.mjs` als `application/javascript` und `.wasm` als `application/wasm` bereit.

## Docker

### Dockerhub

Sie können die neueste Version des Images mit folgendem Befehl von Dockerhub beziehen:

```bash
docker pull linwooddev/butterfly
```

Die Tags sind:

- `:latest` ist der aktuelle Main-Branch
- `:dev` ist der aktuelle Develop-Branch
- `:stable` ist der neueste stabile Release (wie der Git-Tag)
- `:nightly` ist der neueste Nightly-Release (wie der Git-Tag)
- Tags, die mit `:v` beginnen, sind Releases

Starte den Server mit: `docker run -p 8080:80 -d linwooddev/butterfly`.

### Selbst bauen

Klonen Sie das Repository und führen Sie im Stammverzeichnis `docker build -t linwood-butterfly .` aus.
Starte den Server mit: `docker run -p 8080:80 -d linwood-butterfly`.
