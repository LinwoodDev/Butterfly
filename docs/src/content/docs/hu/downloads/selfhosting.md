---
title: Saját kiszolgáló
---

![Stabil verzió](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Éjszakai verzió](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Saját Butterfly-webszervert egyszerűen üzemeltethet.

## Egyszerű kiszolgáló

Telepítse a Fluttert és [a Rustot a rustup segítségével](https://rustup.rs). Egyszer készítse elő a webes
eszközöket, majd a tároló gyökérkönyvtárából indítsa az összeállítást. A Flutter az `app/web/pkg` könyvtárból a kiadásba másolja a létrehozott
OneNote-elemzőt.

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

A fájlokat az `app/build/web` könyvtárból szolgálja ki. Ha nincs az URL-címnek megfelelő fájl,
az `index.html` fájlt küldje vissza. Így a felhasználók megnyithatják és újratölthetik az olyan közvetlen hivatkozásokat is, mint az `/embed`
és a `/local/...`. Wasm-verzióknál az `.mjs` fájlok típusa `application/javascript`,
a `.wasm` fájloké pedig `application/wasm` legyen.

## Docker

### Docker Hub

A képfájl legújabb verzióját a következő paranccsal töltheti le a Docker Hubról:

```bash
docker pull linwooddev/butterfly
```

A címkék jelentése:

- `:latest` a main ág aktuális állapota
- `:dev` a develop ág aktuális állapota
- `:stable` a legújabb stabil kiadás (a Git-címkének megfelelően)
- `:nightly` a legújabb éjszakai kiadás (a Git-címkének megfelelően)
- A `:v` kezdetű címkék kiadásokat jelölnek

A szervert ezzel a paranccsal indíthatja el: `docker run -p 8080:80 -d linwooddev/butterfly`.

### Fordítás forrásból

Klónozza a tárolót, és futtassa a gyökérkönyvtárából a `docker build -t linwood-butterfly .` parancsot.
A szervert ezzel a paranccsal indíthatja el: `docker run -p 8080:80 -d linwood-butterfly`.
