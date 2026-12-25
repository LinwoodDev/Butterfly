---
title: "직접 빌드하기"
---

1. Git과 `app/pubspec.yaml`에 지정된 버전의 Flutter를 설치하세요.
2. 저장소 복제
3. 앱 디렉터리로 이동
4. Flutter 도구로 애플리케이션을 컴파일하세요.
   - `flutter build apk`
   - `flutter build appbundle`
   - [OneNote와 오프라인 사용을 지원하는 웹 버전 빌드](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   그다음 ‘Payload’ 폴더를 만들고 Runner.app을 그 안에 복사한 후 Payload 폴더를 ZIP으로 압축하세요. 그런 다음 확장자를 ‘.zip’에서 ‘.ipa’로 바꾸세요.
5. 컴파일된 파일은 build 디렉터리에 있습니다.

## 오프라인 빌드

패키징 도우미는 온라인으로 의존성을 준비하는 단계와
로컬 의존성으로 빌드하는 단계를 분리합니다. Dart 명령 하나로
Android, Linux, Windows, macOS, iOS 및 웹을 지원합니다. `app/pubspec.yaml`에 지정된 Flutter 버전과
[rustup](https://rustup.rs)을 설치하고 대상 플랫폼에 필요한 다음 도구를 설치하세요.

| `--platform` | 빌드 호스트                  | 추가 요구 사항                                                     | `app/build/` 아래의 출력 경로                                |
| ------------ | ----------------------- | ------------------------------------------------------------ | ----------------------------------------------------- |
| `android`    | Linux, Windows 또는 macOS | Java 및 라이선스에 동의한 Android SDK                                 | `app/outputs/flutter-apk/app-<flavor>-release.apk`    |
| `linux`      | Linux                   | Flutter용 Linux 개발 라이브러리, CMake, Ninja, Clang 및 libsecret 헤더  | `linux/<arch>/<flavor>/release/bundle/`               |
| `windows`    | Windows                 | Visual Studio의 Flutter 데스크톱 빌드 도구                            | `windows/<arch>/<flavor>/runner/Release/`             |
| `macos`      | macOS                   | Xcode 및 프로젝트의 Apple용 의존성 관리 도구                               | `macos/Build/Products/Release/butterfly.app`          |
| `ios`        | macOS                   | Xcode 및 프로젝트의 Apple용 의존성 관리 도구                               | `ios/iphoneos/Runner.app`(서명되지 않음) |
| `web`        | Linux, Windows 또는 macOS | PATH에 등록된 `wasm-pack` 0.15.0 | OneNote Wasm 라이브러리와 오프라인 서비스 워커를 포함하는 `web/`          |

저장소 루트에서 다음 명령을 실행하세요.
두 단계 모두 같은 플랫폼을 선택하세요. `--platform`을 생략하면 호스트 운영체제가 기본값으로 사용됩니다.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

예를 들어 Linux 데스크톱 번들에는 `--platform linux`를,
웹 앱에는 `--platform web`을 사용하세요. 나이틀리 앱에는 `--flavor nightly`를 사용하세요.
기본값은 production입니다. 빌드 명령은 준비한 빌드 종류와 아키텍처를 기억합니다.
이를 변경하려면 준비 단계를 다시 실행해야 합니다.

추가 `--dart-define=KEY=VALUE` 옵션도 기억합니다. 빌드 명령은
크기 보고서용 `--analyze-size`와 `--code-size-directory` 옵션도 지원합니다.

Android에는 기본적으로 ARMv7, ARM64 및 x86_64가 포함됩니다. 크기가 더 작은 APK를 준비하려면
`--target-platform android-arm64`를 전달하세요. Linux와 Windows에서는
호스트 아키텍처가 기본값입니다. Linux에서는 ARM64 호스트의 `--target-platform linux-arm64`와 같이
호스트와 일치하는 대상을 명시적으로 지정할 수도 있습니다. Windows는 Flutter가 선택한
호스트 아키텍처를 사용합니다. macOS는 Intel 및 Apple Silicon 라이브러리를 모두 준비하며,
iOS는 코드 서명 없이 ARM64 기기용으로 빌드합니다. 웹 빌드에서는
파서가 고정한 Rust 도구 모음과 `wasm32-unknown-unknown` 대상을 사용합니다.

의존성은 `.offline-build/<platform>`에 저장됩니다. 여기에는 전용 Pub 캐시,
Cargo 캐시, 사용하는 경우 PDFium 아카이브 및 Android의 Gradle 캐시가 포함됩니다.
다른 위치를 지정하려면 두 명령 모두에 `--cache-dir /path/to/cache`를 사용하세요.
Flutter와 네이티브 SDK 구성 요소, 설치된 Rust 도구 모음, 네이티브 빌드
도구의 캐시는 기존 설치 위치에 유지됩니다. 두 단계 사이에 이러한 항목과 준비된 캐시,
체크아웃한 소스 및 플랫폼 빌드 디렉터리를 같은 컴퓨터에
그대로 두세요. Apple 빌드에는 준비된 CocoaPods/Swift 패키지 의존성도 필요합니다.
웹 빌드에는 준비된 `wasm-pack` 도구와 해당 캐시가 필요합니다.
`tools/.dart_tool`과 도우미에 설치된 Pub 의존성도 사용할 수 있는 상태로 두세요.
오프라인 단계에서 Dart가 자동으로 의존성을 확인하지 않도록
위와 같이 스크립트를 직접 호출하세요.

도우미는 전용 Pub 캐시에서만 PDFium 다운로드 훅을 교체합니다. Android, Linux, Windows, macOS 아카이브 구조를 지원합니다.
iOS에서는 기존 Core Graphics 구현을 유지하며
웹에서는 패키지에 포함된 Wasm 에셋을 사용합니다.
오프라인 빌드 시 Pub은 `--offline --enforce-lockfile`을 사용하고 Android의 Gradle은
오프라인으로 의존성을 확인하며 Cargo는 오프라인 모드와 고정된
의존성 그래프를 사용합니다.
잠금 파일, 빌드 구성 또는 PDFium 아카이브가 변경되면 준비 단계를 다시 실행해야 합니다.
필요한 의존성이 누락되면 빌드가 실패합니다. SDK와 다른 빌드 도구에서도
예기치 않은 네트워크 요청이 없는지 확인하려면 네트워크를 끈 상태에서
로컬 빌드 도구 프로세스의 루프백만 허용하고 빌드를 실행하세요.

기존 Android, Linux, Windows, macOS, iOS 및 웹 CI 작업은 도우미의
준비 단계와 빌드 단계를 실행합니다. Android는 오프라인 검사에 레거시 패키징 빌드를 재사용하며
x86_64 데스크톱 작업은 크기 분석 빌드를 재사용합니다. 다른 대상은
같은 작업에서 오프라인 증분 빌드를 다시 수행합니다. Android, Linux 및 웹 검사는
루프백 네트워크만 허용한 상태로 실행됩니다. Windows 및 Apple 빌드는 준비된 네이티브 도구 캐시와
도우미의 오프라인 의존성 확인 기능을 사용합니다.

### 로컬에서 빌드한 PDFium

패키지 제작자는 업스트림 바이너리를 다운로드하는 대신
직접 준비한 PDFium 아카이브를 제공할 수 있습니다.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR`는 `--pdfium-dir` 대신 사용할 수 있습니다. 디렉터리에는 선택한 대상에 해당하는
gzip 압축 tar 아카이브가 있어야 합니다.

| 플랫폼     | 아카이브 이름                              | 각 아카이브에 포함된 라이브러리     |
| ------- | ------------------------------------ | --------------------- |
| Android | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux   | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS   | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

선택한 아키텍처의 파일만 필요합니다. 각 라이브러리는 해당 ABI용
일반 파일이어야 합니다. iOS와 웹에는 이러한 네이티브 아카이브가 필요하지 않습니다. `_pdfiumRelease`가 지정하는 Chromium 브랜치에서 PDFium을 빌드하세요.
이 값은 버전이 고정된 `pdfium_dart` 패키지의 `hook/build.dart`에 있으며
현재는 `chromium/7811`입니다.

도우미는 준비 단계에서 아카이브 내용을 검사하고 SHA-256 해시를 기록합니다.
이 해시는 두 단계 사이의 변경 사항을 감지하지만
제공된 바이너리의 출처를 증명하지는 않습니다. 소스에서 PDFium을 빌드하는 F-Droid의 별도 단계는
그대로 적용됩니다. 도우미는 준비 단계에서 이러한 아카이브가 이미 존재한다고 가정합니다.

도우미를 사용한 후 `flutter pub get` 명령을 `app`에서 실행하면 개발용
기본 의존성 구성이 복원됩니다. 도우미의 전용 캐시를 선택하려면
도우미의 빌드 명령을 다시 실행하세요.
