---
title: الاستضافة الذاتية
---

![رقم الإصدار المستقر](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![رقم الإصدار الليلي](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

يمكنك بسهولة استضافة خادم ويب خاص بك لتشغيل Butterfly.

## خادم بسيط

ثبّت Flutter و[‎Rust باستخدام rustup](https://rustup.rs). جهّز أدوات
الويب مرة واحدة، ثم شغّل البناء من جذر المستودع. ينسخ Flutter محلّل
OneNote المُنشأ من `app/web/pkg` إلى الإصدار.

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

قدّم الملفات من `app/build/web` واستخدم `index.html` عند عدم وجود ملف
يطابق عنوان URL. يتيح ذلك للمستخدمين فتح الروابط المباشرة وإعادة تحميلها، مثل `/embed`
و`/local/...`. لإصدارات Wasm، قدّم ملفات `.mjs` بالنوع `application/javascript` وملفات
`.wasm` بالنوع `application/wasm`.

## Docker

### Docker Hub

يمكنك سحب أحدث إصدار من الصورة من Docker Hub باستخدام:

```bash
docker pull linwooddev/butterfly
```

الوسوم هي:

- يشير `:latest` إلى فرع main الحالي
- يشير `:dev` إلى فرع develop الحالي
- يشير `:stable` إلى أحدث إصدار مستقر (مثل وسم Git)
- يشير `:nightly` إلى أحدث إصدار ليلي (مثل وسم Git)
- الوسوم التي تبدأ بـ `:v` تشير إلى الإصدارات

شغّل الخادم باستخدام `docker run -p 8080:80 -d linwooddev/butterfly`.

### البناء من المصدر

استنسخ المستودع وشغّل `docker build -t linwood-butterfly .` من جذره.
شغّل الخادم باستخدام `docker run -p 8080:80 -d linwood-butterfly`.
