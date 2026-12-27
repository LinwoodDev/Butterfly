---
title: Vlastní hosting
---

![Stabilní verze](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Noční sestavení](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Vlastní webový server pro Butterfly zprovozníte snadno.

## Jednoduchý server

Nainstalujte Flutter a [Rust pomocí rustupu](https://rustup.rs). Jednorázově připravte nástroje pro web a pak spusťte sestavení z kořenového adresáře repozitáře. Flutter zkopíruje vygenerovaný analyzátor OneNotu z `app/web/pkg` do výsledné verze.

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

Poskytujte soubory z `app/build/web`. Pokud adrese URL neodpovídá žádný soubor, vraťte `index.html`. Uživatelé tak mohou otevřít a znovu načíst přímé odkazy jako `/embed` a `/local/...`. U sestavení Wasm poskytujte soubory `.mjs` s typem `application/javascript` a `.wasm` s typem `application/wasm`.

## Docker

### Docker Hub

Nejnovější obraz z Docker Hubu stáhnete následujícím příkazem.

```bash
docker pull linwooddev/butterfly
```

K dispozici jsou tyto značky.

- `:latest` odpovídá aktuálnímu stavu větve main
- `:dev` odpovídá aktuálnímu stavu větve develop
- `:stable` je nejnovější stabilní verze (stejně jako stejnojmenná značka v Gitu)
- `:nightly` je nejnovější noční sestavení (stejně jako stejnojmenná značka v Gitu)
- Značky začínající na `:v` označují vydané verze

Server spustíte příkazem `docker run -p 8080:80 -d linwooddev/butterfly`.

### Vlastní sestavení

Naklonujte repozitář a v jeho kořenovém adresáři spusťte `docker build -t linwood-butterfly .`.
Server spustíte příkazem `docker run -p 8080:80 -d linwood-butterfly`.
