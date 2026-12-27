---
title: אירוח עצמי
---

![גרסה יציבה](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![גרסה לילית](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

קל מאוד להפעיל שרת אינטרנט משלכם ל־Butterfly.

## שרת פשוט

התקינו את Flutter ואת [Rust בעזרת rustup](https://rustup.rs). הכינו את כלי הבנייה
לאינטרנט פעם אחת ואז בצעו את הבנייה משורש המאגר. Flutter מעתיק את מנתח
OneNote שנוצר מתוך `app/web/pkg` אל הגרסה להפצה.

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

הגישו קבצים מתוך `app/build/web` והחזירו את `index.html` אם שום קובץ
אינו תואם לכתובת. כך יוכלו משתמשים לפתוח ולטעון מחדש קישורים ישירים כמו `/embed`
ו־`/local/...`. בגרסאות Wasm הגישו קובצי `.mjs` כ־`application/javascript`
וקובצי `.wasm` כ־`application/wasm`.

## Docker

### Docker Hub

אפשר למשוך את הגרסה האחרונה של דמות Docker מ־Docker Hub באמצעות:

```bash
docker pull linwooddev/butterfly
```

התגיות הן:

- `:latest` הוא המצב הנוכחי של הענף main
- `:dev` הוא המצב הנוכחי של הענף develop
- `:stable` הוא הגרסה היציבה האחרונה (כמו תגית Git)
- `:nightly` הוא הגרסה הלילית האחרונה (כמו תגית Git)
- תגיות שמתחילות ב־`:v` מציינות גרסאות שפורסמו

הפעילו את השרת באמצעות `docker run -p 8080:80 -d linwooddev/butterfly`.

### בנייה מקוד המקור

שכפלו את המאגר והריצו `docker build -t linwood-butterfly .` מתיקיית השורש שלו.
הפעילו את השרת באמצעות `docker run -p 8080:80 -d linwood-butterfly`.
