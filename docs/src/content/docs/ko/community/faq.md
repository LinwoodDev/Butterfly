---
title: 자주 묻는 질문
---

자주 묻는 질문을 모았습니다.

## 웹

### 웹 버전은 어떻게 설치하나요?

제목 표시줄의 설치 버튼을 클릭하면 웹 버전을 설치할 수 있습니다.
설치한 후에는 오프라인에서도 앱을 사용할 수 있습니다.

### Brave에서 Butterfly가 로드되지 않음

Brave의 Shields 설정에서 ‘핑거프린팅 차단’을 ‘공격적’으로 설정한 경우 ‘표준’ 또는 일반 ‘핑거프린팅 차단’으로 변경하세요.
주소 표시줄의 방패 아이콘을 클릭하면 설정을 변경할 수 있습니다.
브라우저를 최신 버전으로 업데이트해 보세요.

## 모바일

### S펜이 인식되지 않음

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

현재 동작과 해결 방법은 [스타일러스 지원](/docs/v2/stylus-support/)을 참고하세요.

Flutter 프레임워크에서 제공하는 입력 기능을 사용하고 있습니다.
진행 상황은 [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)에서 확인할 수 있습니다.

### Butterfly가 느림

Butterfly는 업데이트마다 성능을 개선하지만 기기가 문제의 원인일 때도 있습니다.

1. 먼저 기기의 절전 모드를 끄세요.
2. 기기가 지원한다면 화면 주사율을 최댓값으로 설정하세요.

이렇게 하면 Butterfly가 화면을 더 자주 갱신하여 입력에 빠르게 반응합니다.

그래도 해결되지 않으면 Matrix(권장), Discord 또는 GitHub에 문제를 알려 주세요.

### 백그라운드에서 Butterfly가 다시 시작됨

Butterfly의 배터리 최적화를 끄세요.  
배터리 최적화는 전력을 절약하기 위해 앱의 백그라운드 동작을 제한합니다.

삼성을 비롯한 여러 제조사의 기기는 자주 비정상 종료되거나 기기를 과열시키는 앱의 배터리 사용을 엄격하게 제한하는 경우가 많습니다.

Butterfly의 배터리 최적화를 끄는 방법을 모른다면 [Dont kill my app!](https://dontkillmyapp.com/) 사이트를 참고하세요.

### iOS 지원

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

iOS에서는 Butterfly 미리 보기 버전을 사용할 수 있습니다. [여기](https://butterfly.linwood.dev/downloads/ios)를 클릭하여 다운로드하세요. App Store에 등록되지 않은 이유는 [여기](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878)에서 확인하세요.

## 데스크톱

### 스타일러스 입력이 인식되지 않음

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

현재 동작, 설정 및 관련 이슈 링크는 [스타일러스 지원](/docs/v2/stylus-support/)을 참고하세요.

Flutter 프레임워크에서 제공하는 입력 기능을 사용하고 있습니다.
관련 이슈가 이미 등록되어 있습니다.
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

이미 오래전에 보고된 문제들입니다. 현재로서는 웹 버전이 정상적으로 작동할 것입니다.
