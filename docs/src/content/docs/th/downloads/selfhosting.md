---
title: การโฮสต์ด้วยตนเอง
---

![หมายเลขรุ่นเสถียร](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![หมายเลขรุ่น Nightly](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

การโฮสต์เว็บเซิร์ฟเวอร์ Butterfly เองทำได้ง่ายมาก

## เซิร์ฟเวอร์แบบง่าย

ติดตั้ง Flutter และ [Rust ด้วย rustup](https://rustup.rs) เตรียมเครื่องมือเว็บครั้งเดียว แล้วบิลด์จากรากของที่เก็บโค้ด Flutter จะคัดลอกตัวแยกวิเคราะห์ OneNote ที่สร้างขึ้นจาก `app/web/pkg` ไปยังรุ่นเผยแพร่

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

ให้บริการไฟล์จาก `app/build/web` และใช้ `index.html` เมื่อไม่มีไฟล์ตรงกับ URL ผู้ใช้จึงเปิดและโหลดลิงก์ตรงซ้ำได้ เช่น `/embed` และ `/local/...` สำหรับบิลด์ Wasm ให้ส่ง `.mjs` ในรูปแบบ `application/javascript` และ `.wasm` ในรูปแบบ `application/wasm`

## Docker

### Docker Hub

ดึงอิมเมจรุ่นล่าสุดจาก Docker Hub ได้ด้วยคำสั่งต่อไปนี้

```bash
docker pull linwooddev/butterfly
```

แท็กมีดังนี้

- `:latest` คือสาขา main ปัจจุบัน
- `:dev` คือสาขา develop ปัจจุบัน
- `:stable` คือรุ่นเสถียรล่าสุด (เหมือนแท็ก Git)
- `:nightly` คือรุ่น nightly ล่าสุด (เหมือนแท็ก Git)
- แท็กที่ขึ้นต้นด้วย `:v` คือรุ่นที่เผยแพร่

เริ่มเซิร์ฟเวอร์ด้วย `docker run -p 8080:80 -d linwooddev/butterfly`

### การคอมไพล์ด้วยตนเอง

โคลนที่เก็บโค้ดแล้วเรียก `docker build -t linwood-butterfly .` จากไดเรกทอรีราก
เริ่มเซิร์ฟเวอร์ด้วย `docker run -p 8080:80 -d linwood-butterfly`
