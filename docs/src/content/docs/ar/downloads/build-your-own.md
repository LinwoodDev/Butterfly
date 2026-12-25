---
title: "بناء نسختك الخاصة"
---

1. ثبّت Git وإصدار Flutter المحدّد في `app/pubspec.yaml`
2. استنساخ المستودع
3. انتقل إلى دليل التطبيق
4. استخدم أداة Flutter لترجمة الشيفرة وبناء التطبيق
   - `flutter build apk`
   - `flutter build appbundle`
   - [بناء إصدار الويب مع دعم OneNote والعمل دون اتصال](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   بعد ذلك، أنشئ مجلدًا باسم «Payload»، وانسخ Runner.app إليه ثم اضغط المجلد بصيغة ZIP. ثم غيّر الامتداد من ‎.zip إلى ‎.ipa.
5. الملفات المجمعة موجودة في دليل البناء

## البناء دون اتصال

تفصل أداة التحزيم المساعدة بين تجهيز التبعيات عبر الإنترنت والبناء باستخدام
التبعيات المحلية. تدعم Android وLinux وWindows وmacOS وiOS والويب من خلال
أمر Dart واحد. ثبّت إصدار Flutter المحدّد في `app/pubspec.yaml` و[‎rustup](https://rustup.rs)
بالإضافة إلى الأدوات المطلوبة للمنصة المستهدفة:

| `--platform` | نظام البناء المضيف        | متطلبات إضافية                                                                 | المخرجات ضمن `app/build/`                                                |
| ------------ | ------------------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------------ |
| `android`    | Linux أو Windows أو macOS | Java وAndroid SDK مع قبول التراخيص                                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                       |
| `linux`      | Linux                     | مكتبات تطوير Flutter لنظام Linux وCMake وNinja وClang وملفات ترويسات libsecret | `linux/<arch>/<flavor>/release/bundle/`                                  |
| `windows`    | Windows                   | أدوات بناء تطبيقات سطح المكتب باستخدام Flutter في Visual Studio                | `windows/<arch>/<flavor>/runner/Release/`                                |
| `macos`      | macOS                     | Xcode وأدوات إدارة تبعيات Apple الخاصة بالمشروع                                | `macos/Build/Products/Release/butterfly.app`                             |
| `ios`        | macOS                     | Xcode وأدوات إدارة تبعيات Apple الخاصة بالمشروع                                | `ios/iphoneos/Runner.app` (بلا توقيع)                 |
| `web`        | Linux أو Windows أو macOS | `wasm-pack` بالإصدار 0.15.0 ضمن PATH           | `web/`، بما في ذلك مكتبة OneNote بصيغة Wasm وعامل الخدمة للعمل دون اتصال |

شغّل هذه الأوامر من جذر المستودع، واختر المنصة نفسها في كلتا
الخطوتين. إذا أغفلت `--platform`، تكون قيمته الافتراضية نظام التشغيل المضيف:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

مثلًا، استخدم `--platform linux` لحزمة سطح المكتب على Linux أو `--platform web`
لتطبيق الويب. استخدم `--flavor nightly` للتطبيق الليلي. نسخة الإنتاج هي
الافتراضية. يتذكّر أمر البناء النسخة والمعماريات التي جرى تجهيزها،
ويتطلّب تغييرها إعادة التجهيز.

تُحفظ خيارات `--dart-define=KEY=VALUE` الإضافية أيضًا. يقبل أمر البناء
أيضًا `--analyze-size` و`--code-size-directory` لإنشاء تقارير الحجم.

يشمل Android افتراضيًا معماريات ARMv7 وARM64 وx86_64. مرّر
`--target-platform android-arm64` لتجهيز ملف APK أصغر. يستخدم Linux وWindows
معمارية المضيف افتراضيًا. يقبل Linux أيضًا تحديد هدف مطابق صراحةً،
مثل `--target-platform linux-arm64` على مضيف بمعمارية ARM64. يستخدم Windows معمارية
المضيف التي يختارها Flutter. يجهّز macOS مكتبات لكلّ من Intel وApple Silicon،
ويُبنى إصدار iOS لأجهزة ARM64 دون توقيع الشيفرة. يستخدم بناء الويب
سلسلة أدوات Rust المثبّتة على الإصدار المحدّد للمحلّل مع الهدف `wasm32-unknown-unknown`.

تُخزَّن التبعيات في `.offline-build/<platform>`، بما فيها ذاكرة تخزين مؤقت خاصة لـ Pub،
وذاكرة Cargo المؤقتة، وأرشيفات PDFium عند استخدامها، وذاكرة Gradle المؤقتة لنظام Android.
استخدم `--cache-dir /path/to/cache` مع كلا الأمرين لاختيار موقع آخر.
تبقى مكوّنات Flutter وحزم SDK الأصلية وسلاسل أدوات Rust المثبّتة وذاكرات التخزين المؤقت
لأدوات البناء الأصلية في مواقع تثبيتها. أبقِ هذه المكوّنات وذاكرة التخزين المؤقت المجهّزة
ونسخة المستودع المحلية وأدلة بناء المنصات على الجهاز نفسه بين
الخطوتين. تحتاج إصدارات Apple أيضًا إلى تبعيات حزم CocoaPods وSwift المجهّزة،
وتحتاج إصدارات الويب إلى أدوات `wasm-pack` المجهّزة وذاكرتها المؤقتة.
احرص أيضًا على إتاحة `tools/.dart_tool` وتبعيات Pub المثبّتة للأداة المساعدة.
استدعِ البرنامج النصي مباشرةً كما هو موضّح أعلاه لتجنّب قيام Dart بحلّ التبعيات
تلقائيًا أثناء الخطوة التي تجري دون اتصال.

تستبدل الأداة المساعدة آلية تنزيل PDFium في ذاكرة Pub المؤقتة الخاصة بها فقط. وهي
تدعم بنية أرشيفات Android وLinux وWindows وmacOS. ويحتفظ iOS بتطبيقه
الحالي المعتمد على Core Graphics، ويستخدم الويب موارد Wasm المحزّمة معه.
أثناء البناء دون اتصال، يستخدم Pub الخيارين `--offline --enforce-lockfile`، ويحلّ Gradle في Android
التبعيات دون اتصال، ويستخدم Cargo وضع عدم الاتصال ومخطط تبعيات
مقفلًا.
يتطلّب تغيير ملفات القفل أو إعدادات البناء أو أرشيفات PDFium إعادة التجهيز.
يفشل البناء إذا فُقدت أي تبعيات. للتحقّق من أن حزم SDK وأدوات البناء
الأخرى لا ترسل بدورها طلبات شبكة غير متوقعة، شغّل البناء مع تعطيل الشبكة
والسماح باتصال الاسترجاع المحلي لعمليات أدوات البناء.

تنفّذ مهام التكامل المستمر الحالية لأنظمة Android وLinux وWindows وmacOS وiOS والويب
خطوتَي التجهيز والبناء بالأداة المساعدة. يعيد Android استخدام نسخة التحزيم القديم لفحص البناء دون
اتصال، وتعيد مهام سطح المكتب لمعمارية x86_64 استخدام نُسخ تحليل الحجم. تُجري الأهداف الأخرى
إعادة بناء تزايدية دون اتصال ضمن المهمة نفسها. تعمل فحوص Android وLinux والويب
باتصال الاسترجاع المحلي فقط. تستخدم إصدارات Windows وApple آلية الأداة المساعدة
لحلّ التبعيات دون اتصال مع ذاكرات الأدوات الأصلية المؤقتة المجهّزة.

### مكتبة PDFium المبنية محليًا

يمكن لمعدّي الحزم توفير أرشيفات PDFium الخاصة بهم بدلًا من تنزيل الملفات الثنائية
من المصدر الأصلي:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

يمكن استخدام `PDFIUM_ARCHIVE_DIR` بديلًا عن `--pdfium-dir`. يجب أن يحتوي الدليل على
أرشيفات tar الخاصة بالهدف المحدّد والمضغوطة باستخدام gzip:

| المنصة  | أسماء الأرشيفات                      | المكتبة داخل كل أرشيف |
| ------- | ------------------------------------ | --------------------- |
| Android | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux   | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS   | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

لا يلزم سوى المعماريات المحدّدة. يجب أن تكون كل مكتبة ملفًا عاديًا
لواجهة ABI المقابلة. لا يحتاج iOS ولا الويب إلى هذه الأرشيفات الأصلية. ابنِ
PDFium من فرع Chromium الذي يحدّده `_pdfiumRelease` في حزمة
`pdfium_dart` المقفلة، داخل الملف `hook/build.dart`. الفرع حاليًا هو `chromium/7811`.

تفحص الأداة المساعدة محتويات الأرشيفات وتسجّل قيم تجزئة SHA-256 أثناء التجهيز.
تكشف هذه القيم التغييرات بين الخطوتين، لكنها لا تثبت
مصدر الملفات الثنائية المقدّمة. تظل خطوات F-Droid المنفصلة لبناء PDFium من
الشيفرة المصدرية سارية. تتوقع الأداة المساعدة وجود تلك الأرشيفات أثناء التجهيز.

بعد استخدام الأداة المساعدة، شغّل `flutter pub get` في `app` لاستعادة إعدادات
التبعيات المعتادة للتطوير. شغّل أمر البناء الخاص بالأداة المساعدة مرة أخرى
لاختيار ذاكرتها المؤقتة الخاصة.
