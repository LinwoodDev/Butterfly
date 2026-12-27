---
title: 직접 호스팅
---

![안정판 버전](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![나이틀리 버전](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Butterfly 웹 서버를 직접 호스팅하는 방법은 간단합니다.

## 간단한 서버

Flutter와 [rustup을 사용한 Rust](https://rustup.rs)를 설치하세요. 웹 도구를 한 번
준비한 다음 저장소 루트에서 빌드하세요. Flutter는 생성된
OneNote 파서를 `app/web/pkg`에서 릴리스로 복사합니다.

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

`app/build/web`에서 파일을 제공하고 URL에 일치하는 파일이 없으면
`index.html`을 대신 제공하세요. 그러면 사용자가 `/embed`나 `/local/...` 같은 직접 링크를
열고 새로고침할 수 있습니다. Wasm 빌드에서는 `.mjs`를 `application/javascript`로,
`.wasm`을 `application/wasm`으로 제공하세요.

## Docker

### Docker Hub

다음 명령으로 Docker Hub에서 최신 이미지를 가져올 수 있습니다.

```bash
docker pull linwooddev/butterfly
```

사용 가능한 태그는 다음과 같습니다.

- `:latest`는 현재 main 브랜치입니다.
- `:dev`는 현재 develop 브랜치입니다.
- `:stable`은 Git 태그와 마찬가지로 최신 안정 릴리스입니다.
- `:nightly`는 Git 태그와 마찬가지로 최신 나이틀리 릴리스입니다.
- `:v`로 시작하는 태그는 릴리스를 나타냅니다.

`docker run -p 8080:80 -d linwooddev/butterfly` 명령으로 서버를 시작하세요.

### 소스에서 직접 빌드

저장소를 복제한 뒤 루트에서 `docker build -t linwood-butterfly .` 명령을 실행하세요.
`docker run -p 8080:80 -d linwood-butterfly` 명령으로 서버를 시작하세요.
