---
title: Oma palvelin
---

![Vakaa versio](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Yöversio](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Oman Butterfly-verkkopalvelimen ylläpito on helppoa.

## Yksinkertainen palvelin

Asenna Flutter ja [Rust rustupin avulla](https://rustup.rs). Valmistele verkkotyökalut kerran ja käynnistä sitten käännös koodivaraston juuresta. Flutter kopioi luodun OneNote-jäsentimen hakemistosta `app/web/pkg` julkaisuun.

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

Tarjoa tiedostot hakemistosta `app/build/web`. Jos URL-osoitetta vastaavaa tiedostoa ei löydy, palauta `index.html`. Näin käyttäjät voivat avata ja ladata uudelleen suoria linkkejä, kuten `/embed` ja `/local/...`. Tarjoa Wasm-versioissa `.mjs`-tiedostot tyypillä `application/javascript` ja `.wasm`-tiedostot tyypillä `application/wasm`.

## Docker

### Docker Hub

Voit ladata uusimman levykuvan Docker Hubista seuraavalla komennolla.

```bash
docker pull linwooddev/butterfly
```

Käytettävissä ovat seuraavat tunnisteet.

- `:latest` on nykyinen main-haara
- `:dev` on nykyinen develop-haara
- `:stable` on uusin vakaa julkaisu (kuten vastaava Git-tunniste)
- `:nightly` on uusin yöversio (kuten vastaava Git-tunniste)
- Alulla `:v` merkityt tunnisteet ovat julkaistuja versioita

Käynnistä palvelin komennolla `docker run -p 8080:80 -d linwooddev/butterfly`.

### Kääntäminen itse

Kloonaa koodivarasto ja suorita sen juurihakemistossa `docker build -t linwood-butterfly .`.
Käynnistä palvelin komennolla `docker run -p 8080:80 -d linwood-butterfly`.
