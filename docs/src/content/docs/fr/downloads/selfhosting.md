---
title: Auto-hébergement
---

![Version stable](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Version nocturne](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Vous pouvez facilement héberger votre propre serveur web Butterfly.

## Serveur simple

Installez Flutter et [Rust avec rustup](https://rustup.rs). Préparez les outils web une première fois, puis lancez la compilation à la racine du dépôt. Flutter copie l’analyseur OneNote généré depuis `app/web/pkg` dans la version distribuée.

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

Servez les fichiers de `app/build/web` et renvoyez `index.html` si aucun fichier ne correspond à l’URL. Les utilisateurs peuvent ainsi ouvrir et recharger des liens directs comme `/embed` et `/local/...`. Pour les compilations Wasm, servez les fichiers `.mjs` en `application/javascript` et les fichiers `.wasm` en `application/wasm`.

## Docker

### Docker Hub

La commande suivante récupère la dernière version de l’image depuis Docker Hub.

```bash
docker pull linwooddev/butterfly
```

Étiquettes disponibles

- `:latest` correspond à la branche principale actuelle
- `:dev` correspond à la branche de développement actuelle
- `:stable` désigne la dernière version stable, comme l’étiquette Git
- `:nightly` désigne la dernière version nocturne, comme l’étiquette Git
- Les étiquettes commençant par `:v` désignent les versions publiées

Lancez le serveur avec `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilation à partir des sources

Clonez le dépôt et exécutez `docker build -t linwood-butterfly .` à la racine.
Lancez le serveur avec `docker run -p 8080:80 -d linwood-butterfly`.
