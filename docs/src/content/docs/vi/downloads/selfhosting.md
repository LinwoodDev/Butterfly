---
title: Tự lưu trữ
---

![Phiên bản ổn định](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Phiên bản hằng đêm](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Bạn có thể dễ dàng tự vận hành máy chủ web Butterfly.

## Máy chủ đơn giản

Cài Flutter và [Rust bằng rustup](https://rustup.rs). Chuẩn bị công cụ web một lần rồi dựng ứng dụng từ thư mục gốc của kho mã. Flutter sao chép trình phân tích OneNote đã tạo từ `app/web/pkg` vào bản phát hành.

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

Phục vụ các tệp từ `app/build/web` và dùng `index.html` khi không có tệp nào khớp với URL. Nhờ vậy, người dùng có thể mở và tải lại các liên kết trực tiếp như `/embed` và `/local/...`. Với bản dựng Wasm, phục vụ `.mjs` với kiểu `application/javascript` và `.wasm` với kiểu `application/wasm`.

## Docker

### Docker Hub

Bạn có thể tải phiên bản mới nhất của ảnh Docker từ Docker Hub bằng lệnh sau.

```bash
docker pull linwooddev/butterfly
```

Các thẻ hiện có

- `:latest` là nhánh main hiện tại
- `:dev` là nhánh develop hiện tại
- `:stable` là bản ổn định mới nhất (giống thẻ Git)
- `:nightly` là bản dựng hằng đêm mới nhất (giống thẻ Git)
- Các thẻ bắt đầu bằng `:v` là các bản phát hành

Khởi động máy chủ bằng `docker run -p 8080:80 -d linwooddev/butterfly`.

### Tự biên dịch

Sao chép kho mã rồi chạy `docker build -t linwood-butterfly .` từ thư mục gốc của kho.
Khởi động máy chủ bằng `docker run -p 8080:80 -d linwood-butterfly`.
