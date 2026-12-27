---
title: Alojamiento propio
---

![Versión estable](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versión nocturna](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Es fácil alojar tu propio servidor web de Butterfly.

## Servidor simple

Instala Flutter y [Rust con rustup](https://rustup.rs). Prepara una vez las herramientas web y compila desde la raíz del repositorio. Flutter copia el analizador de OneNote generado en `app/web/pkg` a la versión publicada.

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

Sirve los archivos de `app/build/web` y devuelve `index.html` si ningún archivo coincide con la URL. Así se pueden abrir y recargar enlaces directos como `/embed` y `/local/...`. En las compilaciones Wasm, sirve `.mjs` como `application/javascript` y `.wasm` como `application/wasm`.

## Docker

### Docker Hub

Este comando descarga la versión más reciente de la imagen desde Docker Hub.

```bash
docker pull linwooddev/butterfly
```

Etiquetas disponibles

- `:latest` corresponde a la rama principal actual
- `:dev` corresponde a la rama de desarrollo actual
- `:stable` es la última versión estable, como la etiqueta de Git
- `:nightly` es la última versión nocturna, como la etiqueta de Git
- Las etiquetas que empiezan por `:v` corresponden a versiones publicadas

Inicia el servidor con `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilación propia

Clona el repositorio y ejecuta `docker build -t linwood-butterfly .` desde su raíz.
Inicia el servidor con `docker run -p 8080:80 -d linwood-butterfly`.
