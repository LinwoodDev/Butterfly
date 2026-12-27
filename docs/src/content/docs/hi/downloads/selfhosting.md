---
title: खुद होस्ट करें
---

![स्थिर संस्करण](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![नाइटली संस्करण](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

अपना Butterfly वेब सर्वर होस्ट करना बहुत आसान है।

## साधारण सर्वर

Flutter और [rustup से Rust](https://rustup.rs) इंस्टॉल करें। वेब टूल एक बार तैयार करें,
फिर रिपॉज़िटरी की रूट डायरेक्टरी से बिल्ड बनाएँ। Flutter तैयार हुआ OneNote पार्सर
`app/web/pkg` से रिलीज़ में कॉपी करता है।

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

फ़ाइलें `app/build/web` से उपलब्ध कराएँ। URL से मेल खाती फ़ाइल
न मिलने पर `index.html` इस्तेमाल करें। इससे उपयोगकर्ता `/embed` और `/local/...` जैसे सीधे लिंक
खोल सकते हैं और दोबारा लोड कर सकते हैं। Wasm बिल्ड के लिए `.mjs` को `application/javascript` के रूप में और
`.wasm` को `application/wasm` के रूप में उपलब्ध कराएँ।

## Docker

### Docker Hub

Docker Hub से इमेज का नवीनतम संस्करण पाने के लिए यह कमांड चलाएँ:

```bash
docker pull linwooddev/butterfly
```

उपलब्ध टैग हैं:

- `:latest` मौजूदा main ब्रांच है
- `:dev` मौजूदा develop ब्रांच है
- `:stable` नवीनतम स्थिर रिलीज़ है (Git टैग की तरह)
- `:nightly` नवीनतम नाइटली रिलीज़ है (Git टैग की तरह)
- `:v` से शुरू होने वाले टैग रिलीज़ दर्शाते हैं

सर्वर शुरू करने के लिए यह कमांड चलाएँ: `docker run -p 8080:80 -d linwooddev/butterfly`।

### सोर्स कोड से बिल्ड करें

रिपॉज़िटरी क्लोन करें और उसकी रूट डायरेक्टरी से `docker build -t linwood-butterfly .` चलाएँ।
सर्वर शुरू करने के लिए यह कमांड चलाएँ: `docker run -p 8080:80 -d linwood-butterfly`।
