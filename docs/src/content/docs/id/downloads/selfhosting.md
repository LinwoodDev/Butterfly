---
title: Hosting mandiri
---

![Versi stabil](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versi nightly](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Anda dapat menjalankan server web Butterfly sendiri dengan mudah.

## Server sederhana

Pasang Flutter dan [Rust dengan rustup](https://rustup.rs). Siapkan alat web
sekali, lalu jalankan build dari direktori akar repositori. Flutter menyalin pengurai
OneNote yang dihasilkan dari `app/web/pkg` ke dalam rilis.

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

Sajikan berkas dari `app/build/web` dan gunakan `index.html` jika tidak ada berkas yang
cocok dengan URL. Dengan begitu, pengguna dapat membuka dan memuat ulang tautan langsung seperti `/embed`
dan `/local/...`. Untuk build Wasm, sajikan `.mjs` sebagai `application/javascript` dan
`.wasm` sebagai `application/wasm`.

## Docker

### Docker Hub

Anda dapat mengunduh citra terbaru dari Docker Hub menggunakan perintah berikut.

```bash
docker pull linwooddev/butterfly
```

Tag yang tersedia adalah sebagai berikut.

- `:latest` merujuk ke cabang main saat ini
- `:dev` merujuk ke cabang develop saat ini
- `:stable` adalah rilis stabil terbaru (seperti tag Git)
- `:nightly` adalah rilis nightly terbaru (seperti tag Git)
- Tag berawalan `:v` menunjukkan rilis

Jalankan server dengan `docker run -p 8080:80 -d linwooddev/butterfly`.

### Kompilasi sendiri

Klon repositori, lalu jalankan `docker build -t linwood-butterfly .` dari direktori akarnya.
Jalankan server dengan `docker run -p 8080:80 -d linwood-butterfly`.
