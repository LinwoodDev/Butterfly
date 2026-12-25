---
title: "בנייה עצמאית"
---

1. התקינו את Git ואת גרסת Flutter המצוינת ב־`app/pubspec.yaml`
2. שכפול המאגר
3. מעבר לתיקיית היישום
4. השתמשו בכלי Flutter להידור היישום
   - `flutter build apk`
   - `flutter build appbundle`
   - [בנייה לאינטרנט עם תמיכה ב־OneNote ובעבודה ללא רשת](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   לאחר מכן צרו תיקייה בשם "Payload", העתיקו אליה את Runner.app ודחסו את התיקייה לקובץ ZIP. לאחר מכן שנו את הסיומת מ־".zip" ל־".ipa".
5. הקבצים המהודרים נמצאים בתיקיית הבנייה

## בנייה ללא חיבור לרשת

כלי העזר לאריזה מפריד בין הכנת התלויות בחיבור לרשת לבין בנייה עם
תלויות מקומיות. הוא תומך ב־Android, ב־Linux, ב־Windows, ב־macOS, ב־iOS ובאינטרנט באמצעות
פקודת Dart אחת. התקינו את גרסת Flutter המצוינת ב־`app/pubspec.yaml` ואת
[rustup](https://rustup.rs), וכן את הכלים הדרושים ליעד שלכם:

| `--platform` | סביבת הבנייה            | דרישות מקדימות נוספות                                                               | פלט תחת `app/build/`                                                |
| ------------ | ----------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| `android`    | Linux, Windows או macOS | Java ו־Android SDK לאחר אישור הרישיונות                                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                  |
| `linux`      | Linux                   | ספריות הפיתוח של Flutter ל־Linux, ‏CMake, ‏Ninja, ‏Clang וקובצי הכותרת של libsecret | `linux/<arch>/<flavor>/release/bundle/`                             |
| `windows`    | Windows                 | כלי הבנייה של Visual Studio ליישומי Flutter לשולחן העבודה                           | `windows/<arch>/<flavor>/runner/Release/`                           |
| `macos`      | macOS                   | Xcode וכלי ניהול התלויות של המיזם לפלטפורמות Apple                                  | `macos/Build/Products/Release/butterfly.app`                        |
| `ios`        | macOS                   | Xcode וכלי ניהול התלויות של המיזם לפלטפורמות Apple                                  | `ios/iphoneos/Runner.app` (ללא חתימה)            |
| `web`        | Linux, Windows או macOS | `wasm-pack` בגרסה 0.15.0 ב־PATH                     | `web/`, כולל ספריית Wasm של OneNote ו־service worker לעבודה ללא רשת |

הריצו את הפקודות האלה משורש המאגר ובחרו אותה פלטפורמה לשני
השלבים. אם משמיטים את `--platform`, ברירת המחדל היא מערכת ההפעלה המארחת:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

למשל, השתמשו ב־`--platform linux` לחבילת שולחן עבודה ל־Linux או ב־`--platform web`
ליישום האינטרנט. השתמשו ב־`--flavor nightly` לגרסה הלילית. ברירת המחדל היא
גרסת הייצור. פקודת הבנייה זוכרת את סוג הגרסה והארכיטקטורות שהוכנו.
שינוי שלהם דורש הכנה חוזרת.

גם אפשרויות `--dart-define=KEY=VALUE` נוספות נשמרות. פקודת הבנייה
מקבלת גם את `--analyze-size` ואת `--code-size-directory` ליצירת דוחות גודל.

ב־Android נכללות כברירת מחדל הארכיטקטורות ARMv7, ‏ARM64 ו־x86_64. העבירו
`--target-platform android-arm64` כדי להכין קובץ APK קטן יותר. ב־Linux וב־Windows
ברירת המחדל היא ארכיטקטורת המחשב המארח. ב־Linux אפשר גם לציין במפורש יעד תואם,
למשל `--target-platform linux-arm64` במחשב מארח עם ARM64. ב־Windows נעשה שימוש בארכיטקטורת
המחשב המארח שנבחרה על ידי Flutter. ב־macOS מוכנות ספריות ל־Intel ול־Apple Silicon
גם יחד, וב־iOS נבנית גרסה למכשירי ARM64 ללא חתימת קוד. הבנייה לאינטרנט
משתמשת בשרשרת הכלים של Rust בגרסה הקבועה של המנתח עם היעד `wasm32-unknown-unknown`.

התלויות נשמרות ב־`.offline-build/<platform>`, כולל מטמון פרטי של
Pub, מטמון Cargo, ארכיוני PDFium במידת הצורך ומטמון Gradle של Android.
השתמשו ב־`--cache-dir /path/to/cache` בשתי הפקודות כדי לבחור מיקום אחר.
רכיבי Flutter וערכות הפיתוח של המערכת, שרשראות הכלים המותקנות של Rust ומטמוני כלי
הבנייה של המערכת נשארים במיקומים שבהם הותקנו. השאירו אותם, את המטמון שהוכן,
את עותק העבודה ואת תיקיות הבנייה של הפלטפורמה באותו מחשב בין שני
השלבים. בנייה לפלטפורמות Apple דורשת גם את התלויות שהוכנו לחבילות CocoaPods/Swift.
בנייה לאינטרנט דורשת את כלי `wasm-pack` שהוכנו ואת המטמון שלהם.
השאירו זמינים גם את `tools/.dart_tool` ואת תלויות Pub המותקנות של כלי העזר.
הפעילו את הסקריפט ישירות כמודגם למעלה כדי ש־Dart לא יפתור תלויות
אוטומטית בשלב העבודה ללא רשת.

כלי העזר מחליף את מנגנון ההורדה של PDFium רק במטמון Pub הפרטי שלו. הוא
תומך במבני הארכיונים של Android, ‏Linux, ‏Windows ו־macOS. ב־iOS נשמר
המימוש הקיים של Core Graphics ובגרסת האינטרנט משמשים משאבי Wasm הארוזים שלה.
בבנייה ללא רשת, Pub משתמש ב־`--offline --enforce-lockfile`, ‏Gradle של Android
פותר תלויות ללא רשת, ו־Cargo פועל במצב לא מקוון עם גרף
תלויות נעול.
שינויים בקובצי הנעילה, בתצורת הבנייה או בארכיוני PDFium דורשים הכנה חוזרת.
תלויות חסרות יגרמו לכישלון הבנייה. כדי לוודא שגם ערכות הפיתוח וכלי
בנייה אחרים אינם שולחים בקשות רשת בלתי צפויות, הריצו את הבנייה כשהרשת
מושבתת ואפשרו תקשורת בלולאה חוזרת לתהליכי הבנייה המקומיים.

משימות ה־CI הקיימות ל־Android, ‏Linux, ‏Windows, ‏macOS, ‏iOS ולאינטרנט מריצות את
שלבי ההכנה והבנייה של כלי העזר. ב־Android נעשה שימוש חוזר בבנייה באריזה הישנה לבדיקה ללא
רשת, ומשימות שולחן העבודה ל־x86_64 משתמשות שוב בבניות לניתוח גודל. יעדים אחרים
מבצעים בנייה חוזרת מצטברת ללא רשת באותה משימה. בדיקות Android, ‏Linux והאינטרנט
פועלות עם תקשורת בלולאה חוזרת בלבד. בניות Windows ו־Apple משתמשות במנגנון
פתרון התלויות הלא מקוון של כלי העזר עם מטמוני כלי המערכת שהוכנו עבורן.

### בנייה מקומית של PDFium

אורזי חבילות יכולים לספק ארכיוני PDFium משלהם במקום להוריד קבצים בינריים
ממיזם המקור:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` הוא חלופה ל־`--pdfium-dir`. התיקייה חייבת להכיל
את ארכיוני ה־tar של היעד הנבחר כשהם דחוסים ב־gzip:

| פלטפורמה | שמות הארכיונים                       | הספרייה בכל ארכיון    |
| -------- | ------------------------------------ | --------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

נדרשות רק הארכיטקטורות שנבחרו. כל ספרייה חייבת להיות קובץ רגיל
עבור ה־ABI המתאים. ארכיונים אלה אינם נדרשים ב־iOS ובגרסת האינטרנט. בנו את
PDFium מענף Chromium שמוגדר על ידי `_pdfiumRelease` בגרסה הנעולה של
חבילת `pdfium_dart` בקובץ `hook/build.dart`. כרגע זהו הענף `chromium/7811`.

כלי העזר בודק את תוכן הארכיונים ומתעד ערכי גיבוב מסוג SHA-256 בשלב ההכנה.
ערכים אלה מאפשרים לזהות שינויים בין שני השלבים, אך אינם מוכיחים את
מקור הקבצים הבינריים שסופקו. השלבים הנפרדים של F-Droid לבניית PDFium מקוד
המקור עדיין חלים. כלי העזר מצפה שהארכיונים האלה כבר יהיו זמינים בשלב ההכנה.

לאחר השימוש בכלי העזר, הרצת `flutter pub get` בתיקייה `app` משחזרת את תצורת
התלויות הרגילה לפיתוח. הריצו שוב את פקודת הבנייה של כלי העזר כדי
לבחור במטמון הפרטי שלו.
