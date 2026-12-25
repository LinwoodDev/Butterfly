---
title: "Tự biên dịch"
---

1. Cài Git và phiên bản Flutter được chỉ định trong `app/pubspec.yaml`
2. Sao chép kho mã
3. Chuyển đến thư mục ứng dụng
4. Dùng công cụ Flutter để biên dịch ứng dụng
   - `flutter build apk`
   - `flutter build appbundle`
   - [Dựng bản web hỗ trợ OneNote và sử dụng ngoại tuyến](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Sau đó, tạo thư mục tên “Payload”, sao chép Runner.app vào đó rồi nén thư mục Payload thành tệp ZIP. Đổi đuôi “.zip” thành “.ipa”.
5. Các tệp đã biên dịch nằm trong thư mục build

## Biên dịch ngoại tuyến

Công cụ hỗ trợ đóng gói tách bước chuẩn bị các thành phần phụ thuộc trực tuyến khỏi bước dựng ứng dụng bằng các thành phần có sẵn trên máy. Một lệnh Dart duy nhất hỗ trợ Android, Linux, Windows, macOS, iOS và web. Cài phiên bản Flutter chỉ định trong `app/pubspec.yaml` và [rustup](https://rustup.rs), cùng các công cụ cho nền tảng đích.

| `--platform` | Máy dựng ứng dụng         | Yêu cầu bổ sung                                                                     | Đầu ra trong `app/build/`                                       |
| ------------ | ------------------------- | ----------------------------------------------------------------------------------- | --------------------------------------------------------------- |
| `android`    | Linux, Windows hoặc macOS | Java và Android SDK đã chấp nhận giấy phép                                          | `app/outputs/flutter-apk/app-<flavor>-release.apk`              |
| `linux`      | Linux                     | Thư viện phát triển Flutter cho Linux, CMake, Ninja, Clang và tệp tiêu đề libsecret | `linux/<arch>/<flavor>/release/bundle/`                         |
| `windows`    | Windows                   | Bộ công cụ dựng ứng dụng Flutter cho máy tính của Visual Studio                     | `windows/<arch>/<flavor>/runner/Release/`                       |
| `macos`      | macOS                     | Xcode và công cụ quản lý thành phần phụ thuộc của dự án trên nền tảng Apple         | `macos/Build/Products/Release/butterfly.app`                    |
| `ios`        | macOS                     | Xcode và công cụ quản lý thành phần phụ thuộc của dự án trên nền tảng Apple         | `ios/iphoneos/Runner.app` (chưa ký)          |
| `web`        | Linux, Windows hoặc macOS | `wasm-pack` phiên bản 0.15.0 trong PATH             | `web/`, gồm thư viện OneNote Wasm và service worker ngoại tuyến |

Chạy các lệnh sau từ thư mục gốc của kho mã và chọn cùng nền tảng cho cả hai bước. Nếu bỏ qua `--platform`, giá trị mặc định là hệ điều hành của máy đang dùng.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Ví dụ, dùng `--platform linux` cho gói ứng dụng máy tính Linux hoặc `--platform web` cho ứng dụng web. Dùng `--flavor nightly` cho bản dựng hằng đêm. Mặc định là bản chính thức. Lệnh dựng ghi nhớ biến thể và kiến trúc đã chuẩn bị. Nếu thay đổi, bạn phải chuẩn bị lại.

Các tùy chọn `--dart-define=KEY=VALUE` bổ sung cũng được ghi nhớ. Lệnh dựng còn nhận `--analyze-size` và `--code-size-directory` để lập báo cáo kích thước.

Theo mặc định, bản Android gồm ARMv7, ARM64 và x86_64. Truyền `--target-platform android-arm64` để chuẩn bị APK nhỏ hơn. Linux và Windows mặc định dùng kiến trúc của máy đang chạy lệnh. Trên Linux, bạn cũng có thể chỉ định đích tương ứng, chẳng hạn như `--target-platform linux-arm64` trên máy ARM64. Windows dùng kiến trúc máy do Flutter chọn. macOS chuẩn bị thư viện cho cả Intel và Apple Silicon, còn iOS tạo bản dựng cho thiết bị ARM64 mà không ký mã. Bản dựng web dùng bộ công cụ Rust được trình phân tích cú pháp cố định phiên bản với đích `wasm32-unknown-unknown`.

Các thành phần phụ thuộc được lưu trong `.offline-build/<platform>`, gồm bộ nhớ đệm Pub riêng, bộ nhớ đệm Cargo, các tệp nén PDFium nếu có dùng và bộ nhớ đệm Gradle của Android.
Dùng `--cache-dir /path/to/cache` trong cả hai lệnh để chọn vị trí khác.
Flutter, các thành phần SDK gốc, bộ công cụ Rust đã cài và bộ nhớ đệm của công cụ dựng gốc vẫn ở vị trí cài đặt ban đầu. Giữ tất cả các thành phần trên, bộ nhớ đệm đã chuẩn bị, bản sao mã nguồn và các thư mục dựng của nền tảng trên cùng một máy giữa hai bước. Bản dựng cho Apple cần thêm các gói phụ thuộc CocoaPods/Swift đã chuẩn bị. Bản dựng web cần công cụ `wasm-pack` đã chuẩn bị và bộ nhớ đệm tương ứng.
Giữ lại cả `tools/.dart_tool` và các gói Pub đã cài cho công cụ hỗ trợ.
Gọi trực tiếp tập lệnh như trên để Dart không tự động phân giải các thành phần phụ thuộc trong bước ngoại tuyến.

Công cụ hỗ trợ chỉ thay thế hook tải PDFium trong bộ nhớ đệm Pub riêng. Công cụ hỗ trợ cấu trúc tệp nén cho Android, Linux, Windows và macOS. iOS vẫn dùng Core Graphics như trước, còn web dùng tài nguyên Wasm đã đóng gói.
Khi dựng ngoại tuyến, Pub dùng `--offline --enforce-lockfile`, Gradle của Android phân giải các thành phần phụ thuộc ngoại tuyến, còn Cargo dùng chế độ ngoại tuyến với đồ thị phụ thuộc đã khóa.
Nếu thay đổi tệp khóa, cấu hình dựng hoặc tệp nén PDFium, bạn phải chuẩn bị lại.
Thiếu thành phần phụ thuộc sẽ khiến quá trình dựng thất bại. Để kiểm tra xem SDK và các công cụ dựng khác có gửi yêu cầu mạng ngoài dự kiến hay không, hãy tắt mạng khi dựng nhưng vẫn cho phép kết nối vòng lặp nội bộ giữa các tiến trình dựng trên máy.

Các tác vụ CI hiện có cho Android, Linux, Windows, macOS, iOS và web chạy các bước chuẩn bị và dựng của công cụ hỗ trợ. Android dùng lại bản dựng đóng gói kiểu cũ để kiểm tra ngoại tuyến, còn các tác vụ máy tính x86_64 dùng lại bản dựng phân tích kích thước. Các đích khác dựng lại ngoại tuyến theo kiểu tăng dần trong cùng tác vụ. Quá trình kiểm tra Android, Linux và web chỉ cho phép kết nối vòng lặp nội bộ. Bản dựng Windows và Apple dùng cơ chế phân giải phụ thuộc ngoại tuyến của công cụ hỗ trợ cùng bộ nhớ đệm công cụ gốc đã chuẩn bị.

### PDFium biên dịch cục bộ

Người đóng gói có thể tự cung cấp tệp nén PDFium thay vì tải tệp nhị phân từ dự án gốc.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

Bạn có thể dùng `PDFIUM_ARCHIVE_DIR` thay cho `--pdfium-dir`. Thư mục phải chứa các tệp tar nén bằng gzip cho đích đã chọn.

| Nền tảng | Tên tệp nén                          | Thư viện trong mỗi tệp nén |
| -------- | ------------------------------------ | -------------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`         |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`         |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`           |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`      |

Chỉ cần các kiến trúc đã chọn. Mỗi thư viện phải là tệp thông thường dành cho ABI tương ứng. iOS và web không cần các tệp nén thư viện gốc này. Dựng PDFium từ nhánh Chromium mà `_pdfiumRelease` chỉ định trong tệp `hook/build.dart` của gói `pdfium_dart` đã khóa phiên bản. Hiện tại, nhánh đó là `chromium/7811`.

Công cụ hỗ trợ kiểm tra nội dung tệp nén và ghi lại giá trị băm SHA-256 trong bước chuẩn bị.
Các giá trị băm này giúp phát hiện thay đổi giữa hai bước nhưng không xác nhận nguồn gốc của tệp nhị phân được cung cấp. Các bước riêng của F-Droid để dựng PDFium từ mã nguồn vẫn được áp dụng. Các tệp nén này phải có sẵn khi công cụ hỗ trợ chạy bước chuẩn bị.

Sau khi dùng công cụ hỗ trợ, chạy `flutter pub get` trong `app` để khôi phục cấu hình phụ thuộc thông thường dành cho phát triển. Chạy lại lệnh dựng của công cụ hỗ trợ để chọn bộ nhớ đệm riêng.
