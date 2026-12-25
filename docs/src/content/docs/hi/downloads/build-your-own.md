---
title: "खुद बिल्ड करें"
---

1. Git और `app/pubspec.yaml` में बताया गया Flutter संस्करण इंस्टॉल करें
2. रिपॉज़िटरी क्लोन करें
3. ऐप फ़ोल्डर में जाएँ
4. ऐप कंपाइल करने के लिए Flutter टूल इस्तेमाल करें
   - `flutter build apk`
   - `flutter build appbundle`
   - [OneNote और ऑफ़लाइन समर्थन के साथ वेब के लिए बिल्ड बनाएँ](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   इसके बाद "Payload" नाम का फ़ोल्डर बनाएँ, उसमें Runner.app कॉपी करें और Payload फ़ोल्डर की ZIP फ़ाइल बनाएँ। फिर एक्सटेंशन ".zip" से बदलकर ".ipa" कर दें।
5. कंपाइल की गई फ़ाइलें build डायरेक्टरी में हैं।

## ऑफ़लाइन बिल्ड

पैकेजिंग सहायक पहले ऑनलाइन निर्भरताएँ तैयार करता है और फिर अलग चरण में
स्थानीय निर्भरताओं से बिल्ड बनाता है। एक ही Dart कमांड से यह Android, Linux, Windows, macOS, iOS और वेब के लिए
काम करता है। `app/pubspec.yaml` में बताया गया Flutter संस्करण और
[rustup](https://rustup.rs) इंस्टॉल करें। अपने लक्ष्य के लिए ये टूल भी इंस्टॉल करें:

| `--platform` | बिल्ड होस्ट             | अतिरिक्त आवश्यकताएँ                                                         | `app/build/` में आउटपुट                                                 |
| ------------ | ----------------------- | --------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `android`    | Linux, Windows या macOS | Java और Android SDK, जिनके लाइसेंस स्वीकार किए गए हों                       | `app/outputs/flutter-apk/app-<flavor>-release.apk`                      |
| `linux`      | Linux                   | Flutter की Linux डेवलपमेंट लाइब्रेरी, CMake, Ninja, Clang और libsecret हेडर | `linux/<arch>/<flavor>/release/bundle/`                                 |
| `windows`    | Windows                 | Visual Studio के Flutter डेस्कटॉप बिल्ड टूल                                 | `windows/<arch>/<flavor>/runner/Release/`                               |
| `macos`      | macOS                   | Xcode और प्रोजेक्ट की Apple निर्भरताओं के टूल                               | `macos/Build/Products/Release/butterfly.app`                            |
| `ios`        | macOS                   | Xcode और प्रोजेक्ट की Apple निर्भरताओं के टूल                               | `ios/iphoneos/Runner.app` (बिना हस्ताक्षर)           |
| `web`        | Linux, Windows या macOS | PATH में `wasm-pack` 0.15.0                 | `web/`, जिसमें OneNote Wasm लाइब्रेरी और ऑफ़लाइन सर्विस वर्कर शामिल हैं |

रिपॉज़िटरी की रूट डायरेक्टरी से ये कमांड चलाएँ। दोनों चरणों में एक ही
प्लेटफ़ॉर्म चुनें। `--platform` न देने पर डिफ़ॉल्ट रूप से होस्ट का ऑपरेटिंग सिस्टम चुना जाता है:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

उदाहरण के लिए Linux डेस्कटॉप बंडल के लिए `--platform linux` या वेब ऐप के लिए
`--platform web` इस्तेमाल करें। नाइटली ऐप के लिए `--flavor nightly` इस्तेमाल करें। डिफ़ॉल्ट रूप से
प्रोडक्शन चुना जाता है। बिल्ड कमांड तैयार किए गए फ़्लेवर और आर्किटेक्चर याद रखता है।
इन्हें बदलने पर फिर से तैयारी करनी होगी।

`--dart-define=KEY=VALUE` के अतिरिक्त विकल्प भी याद रखे जाते हैं। आकार की रिपोर्ट के लिए बिल्ड कमांड
`--analyze-size` और `--code-size-directory` भी स्वीकार करता है।

Android में डिफ़ॉल्ट रूप से ARMv7, ARM64 और x86_64 शामिल हैं। छोटी APK बनाने के लिए
`--target-platform android-arm64` दें। Linux और Windows में
डिफ़ॉल्ट रूप से होस्ट का आर्किटेक्चर इस्तेमाल होता है। Linux में आप मेल खाता लक्ष्य सीधे भी दे सकते हैं,
जैसे ARM64 होस्ट पर `--target-platform linux-arm64`। Windows में Flutter का चुना हुआ
होस्ट आर्किटेक्चर इस्तेमाल होता है। macOS के लिए Intel और Apple Silicon दोनों की लाइब्रेरी तैयार होती हैं।
iOS का बिल्ड ARM64 डिवाइस के लिए बिना कोड हस्ताक्षर के बनता है। वेब बिल्ड में
`wasm32-unknown-unknown` लक्ष्य के साथ पार्सर के लिए तय Rust टूलचेन इस्तेमाल होता है।

निर्भरताएँ `.offline-build/<platform>` में सहेजी जाती हैं, जिनमें निजी Pub कैश,
Cargo कैश, जहाँ इस्तेमाल हों वहाँ PDFium आर्काइव और Android का Gradle कैश शामिल हैं।
दूसरी जगह चुनने के लिए दोनों कमांड में `--cache-dir /path/to/cache` इस्तेमाल करें।
Flutter और नेटिव SDK घटक, इंस्टॉल किए गए Rust टूलचेन और नेटिव बिल्ड टूल
के कैश अपनी मूल जगहों पर रहते हैं। दोनों चरणों के बीच इन्हें, तैयार कैश,
चेकआउट और प्लेटफ़ॉर्म की बिल्ड डायरेक्टरी को एक ही मशीन पर
रखें। Apple बिल्ड के लिए तैयार CocoaPods/Swift पैकेज निर्भरताएँ भी चाहिए।
वेब बिल्ड के लिए तैयार `wasm-pack` टूल और उनका कैश चाहिए।
`tools/.dart_tool` और सहायक की इंस्टॉल की गई Pub निर्भरताएँ भी उपलब्ध रखें।
स्क्रिप्ट सीधे ऊपर दिखाए अनुसार चलाएँ, ताकि ऑफ़लाइन चरण में Dart अपने आप
निर्भरताएँ हल करने की कोशिश न करे।

सहायक सिर्फ़ अपने निजी Pub कैश में PDFium डाउनलोड हुक बदलता है। यह Android, Linux, Windows और macOS की आर्काइव संरचनाओं का समर्थन करता है।
iOS में मौजूदा Core Graphics कार्यान्वयन बना रहता है और
वेब पर पैकेज किए गए Wasm एसेट इस्तेमाल होते हैं।
ऑफ़लाइन बिल्ड के दौरान Pub में `--offline --enforce-lockfile` इस्तेमाल होता है, Android का Gradle
निर्भरताएँ ऑफ़लाइन हल करता है और Cargo ऑफ़लाइन मोड में लॉक किया हुआ
निर्भरता ग्राफ़ इस्तेमाल करता है।
लॉकफ़ाइल, बिल्ड कॉन्फ़िगरेशन या PDFium आर्काइव बदलने पर तैयारी दोबारा करनी होगी।
निर्भरताएँ न मिलने पर बिल्ड विफल हो जाता है। यह जाँचने के लिए कि SDK और दूसरे बिल्ड टूल भी कोई अप्रत्याशित नेटवर्क अनुरोध नहीं करते,
नेटवर्क बंद करके बिल्ड चलाएँ। स्थानीय बिल्ड टूल प्रक्रियाओं के लिए
लूपबैक चालू रखें।

Android, Linux, Windows, macOS, iOS और वेब के मौजूदा CI जॉब सहायक के
तैयारी और बिल्ड चरण चलाते हैं। Android ऑफ़लाइन जाँच के लिए पुरानी पैकेजिंग वाला बिल्ड फिर इस्तेमाल करता है।
x86_64 डेस्कटॉप जॉब अपने आकार विश्लेषण वाले बिल्ड फिर इस्तेमाल करते हैं। दूसरे लक्ष्य
उसी जॉब में ऑफ़लाइन इन्क्रीमेंटल रीबिल्ड करते हैं। Android, Linux और वेब की जाँच सिर्फ़ लूपबैक नेटवर्किंग के साथ होती है।
Windows और Apple बिल्ड तैयार नेटिव टूल कैश के साथ सहायक की
ऑफ़लाइन निर्भरता समाधान सुविधा इस्तेमाल करते हैं।

### स्थानीय रूप से बिल्ड किया गया PDFium

पैकेज बनाने वाले अपस्ट्रीम बाइनरी डाउनलोड करने के बजाय अपने PDFium
आर्काइव दे सकते हैं:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` को `--pdfium-dir` की जगह इस्तेमाल कर सकते हैं। डायरेक्टरी में चुने गए लक्ष्य के
gzip से कंप्रेस किए गए tar आर्काइव होने चाहिए:

| प्लेटफ़ॉर्म | आर्काइव के नाम                       | हर आर्काइव में लाइब्रेरी |
| ----------- | ------------------------------------ | ------------------------ |
| Android     | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`       |
| Linux       | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`       |
| Windows     | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`         |
| macOS       | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`    |

सिर्फ़ चुने हुए आर्किटेक्चर ज़रूरी हैं। हर लाइब्रेरी संबंधित ABI की
एक सामान्य फ़ाइल होनी चाहिए। iOS और वेब के लिए इन नेटिव आर्काइव की ज़रूरत नहीं है। लॉक किए गए `pdfium_dart` पैकेज की `hook/build.dart` फ़ाइल में `_pdfiumRelease` से निर्दिष्ट
Chromium ब्रांच से PDFium बनाएँ।
फ़िलहाल यह `chromium/7811` है।

सहायक तैयारी के दौरान आर्काइव की सामग्री जाँचता है और SHA-256 हैश दर्ज करता है।
इन हैश से दोनों चरणों के बीच हुए बदलावों का पता चलता है। ये दी गई बाइनरी का
स्रोत प्रमाणित नहीं करते। सोर्स से PDFium बनाने के लिए F-Droid के अलग चरण
अब भी लागू हैं। सहायक को तैयारी के दौरान ये आर्काइव उपलब्ध होने चाहिए।

सहायक इस्तेमाल करने के बाद `app` में `flutter pub get` चलाने से डेवलपमेंट की सामान्य
निर्भरता सेटिंग्स वापस आ जाती हैं। सहायक का निजी कैश चुनने के लिए उसका बिल्ड कमांड
फिर से चलाएँ।
