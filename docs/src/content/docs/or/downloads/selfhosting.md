---
title: ନିଜେ ହୋଷ୍ଟ କରନ୍ତୁ
---

![ସ୍ଥିର ସଂସ୍କରଣ](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![ନାଇଟ୍‌ଲି ସଂସ୍କରଣ](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

ନିଜର Butterfly ୱେବ୍ ସର୍ଭର୍ ହୋଷ୍ଟ କରିବା ଖୁବ୍ ସହଜ।

## ସରଳ ସର୍ଭର

Flutter ଓ [rustup ସହ Rust](https://rustup.rs) ଇନଷ୍ଟଲ୍ କରନ୍ତୁ। ୱେବ୍ ଉପକରଣଗୁଡ଼ିକ ଥରେ
ପ୍ରସ୍ତୁତ କରି ରିପୋଜିଟୋରି ମୂଳରୁ ବିଲ୍ଡ କରନ୍ତୁ। Flutter ତିଆରି ହୋଇଥିବା
OneNote ପାର୍ସର୍ `app/web/pkg` ରୁ ରିଲିଜ୍କୁ କପି କରେ।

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

`app/build/web` ରୁ ଫାଇଲ୍ ପରିବେଷଣ କରନ୍ତୁ ଓ URL ସହ କୌଣସି ଫାଇଲ୍
ନ ମିଶିଲେ `index.html` ବ୍ୟବହାର କରନ୍ତୁ। ଏଥିରେ ବ୍ୟବହାରକାରୀ `/embed`
ଓ `/local/...` ପରି ସିଧା ଲିଙ୍କ୍ ଖୋଲି ଓ ପୁଣି ଲୋଡ୍ କରିପାରିବେ। Wasm ବିଲ୍ଡ ପାଇଁ `.mjs` କୁ `application/javascript` ଓ
`.wasm` କୁ `application/wasm` ଭାବେ ପରିବେଷଣ କରନ୍ତୁ।

## Docker

### Docker Hub

Docker Hub ରୁ ଇମେଜ୍‌ର ନୂଆ ସଂସ୍କରଣ ଆଣିବାକୁ ଚଲାନ୍ତୁ:

```bash
docker pull linwooddev/butterfly
```

ଟ୍ୟାଗ୍‌ଗୁଡ଼ିକ ହେଲା:

- `:latest` ହେଉଛି ବର୍ତ୍ତମାନର main ଶାଖା
- `:dev` ହେଉଛି ବର୍ତ୍ତମାନର develop ଶାଖା
- `:stable` ହେଉଛି ସବୁଠୁ ନୂଆ ସ୍ଥିର ରିଲିଜ୍ (git ଟ୍ୟାଗ୍ ପରି)
- `:nightly` ହେଉଛି ସବୁଠୁ ନୂଆ ନାଇଟ୍‌ଲି ରିଲିଜ୍ (git ଟ୍ୟାଗ୍ ପରି)
- `:v` ରୁ ଆରମ୍ଭ ହେଉଥିବା ଟ୍ୟାଗ୍‌ଗୁଡ଼ିକ ରିଲିଜ୍

ସର୍ଭର୍ ଆରମ୍ଭ କରିବାକୁ ଚଲାନ୍ତୁ: `docker run -p 8080:80 -d linwooddev/butterfly`।

### ଉତ୍ସ କୋଡ୍‌ରୁ ବିଲ୍ଡ କରନ୍ତୁ

ରିପୋଜିଟୋରି କ୍ଲୋନ୍ କରି ତାହାର ମୂଳରୁ `docker build -t linwood-butterfly .` ଚଲାନ୍ତୁ।
ସର୍ଭର୍ ଆରମ୍ଭ କରିବାକୁ ଚଲାନ୍ତୁ: `docker run -p 8080:80 -d linwood-butterfly`।
