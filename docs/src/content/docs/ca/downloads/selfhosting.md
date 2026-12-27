---
title: Allotjament propi
---

![Versió estable](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versió nocturna](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

És molt fàcil allotjar el teu propi servidor web de Butterfly.

## Servidor senzill

Instal·la Flutter i [Rust amb rustup](https://rustup.rs). Prepara les eines
web una vegada i després compila des de l’arrel del repositori. Flutter copia l’analitzador
del OneNote generat a `app/web/pkg` dins de la versió de distribució.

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

Serveix els fitxers des de `app/build/web` i recorre a `index.html` quan cap fitxer
coincideixi amb l’URL. Així, els usuaris poden obrir i tornar a carregar enllaços directes com ara `/embed`
i `/local/...`. Per a compilacions Wasm, serveix els fitxers `.mjs` com a `application/javascript` i
els fitxers `.wasm` com a `application/wasm`.

## Docker

### Docker Hub

Pots obtenir la darrera versió de la imatge de Docker Hub amb aquesta ordre:

```bash
docker pull linwooddev/butterfly
```

Les etiquetes són:

- `:latest` correspon a l’estat actual de la branca main
- `:dev` correspon a l’estat actual de la branca develop
- `:stable` és la darrera versió estable (com l’etiqueta de Git)
- `:nightly` és la darrera versió nocturna (com l’etiqueta de Git)
- Les etiquetes que comencen per `:v` corresponen a versions publicades

Inicia el servidor amb l’ordre `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilació pròpia

Clona el repositori i executa `docker build -t linwood-butterfly .` des de l’arrel.
Inicia el servidor amb l’ordre `docker run -p 8080:80 -d linwood-butterfly`.
