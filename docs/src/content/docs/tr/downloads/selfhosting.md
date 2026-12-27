---
title: Bireysel barındırma
---

![Kararlı sürüm numarası](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Gecelik sürüm numarası](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Butterfly için kendi web sunucunuzu kurmak çok kolaydır.

## Basit sunucu

Flutter’ı ve [rustup ile Rust’ı](https://rustup.rs) kurun. Web araçlarını bir kez hazırlayın, ardından depo kök dizininden derlemeyi başlatın. Flutter, oluşturulan OneNote ayrıştırıcısını `app/web/pkg` dizininden dağıtım sürümüne kopyalar.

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

Dosyaları `app/build/web` dizininden sunun. URL ile eşleşen dosya yoksa `index.html` döndürün. Böylece kullanıcılar `/embed` ve `/local/...` gibi doğrudan bağlantıları açıp yeniden yükleyebilir. Wasm derlemelerinde `.mjs` dosyalarını `application/javascript`, `.wasm` dosyalarını ise `application/wasm` türünde sunun.

## Docker

### Docker Hub

Docker Hub’dan en son imajı şu komutla indirebilirsiniz.

```bash
docker pull linwooddev/butterfly
```

Kullanılabilir etiketler aşağıdadır.

- `:latest` güncel main dalıdır
- `:dev` güncel develop dalıdır
- `:stable` en son kararlı sürümdür (Git etiketiyle aynıdır)
- `:nightly` en son gecelik sürümdür (Git etiketiyle aynıdır)
- `:v` ile başlayan etiketler yayımlanan sürümleri gösterir

Sunucuyu `docker run -p 8080:80 -d linwooddev/butterfly` komutuyla başlatın.

### Kaynaktan derleme

Depoyu klonlayın ve kök dizininde `docker build -t linwood-butterfly .` çalıştırın.
Sunucuyu `docker run -p 8080:80 -d linwood-butterfly` komutuyla başlatın.
