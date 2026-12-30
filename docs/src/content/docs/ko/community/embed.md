---
title: 삽입하기
---

임베드 기능을 사용하면 웹사이트에 앱을 간편하게 삽입할 수 있습니다.
웹사이트에 다음 코드를 추가하세요.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## 옵션

| 옵션         | 유형                                                                                            | 기본값     | 설명                                                                                                                           |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | 저장 기능을 켭니다. 끄면 종료 버튼만 표시됩니다.                                                                 |
| editable   | Boolean (true, false)                                                      | true    | 편집 기능을 켭니다. 끄면 문서가 읽기 전용으로 열립니다.                                                             |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | 전체 화면 동작을 설정합니다. 임베드는 브라우저나 시스템을 자동으로 전체 화면으로 전환하지 않습니다.                                     |
| language   | String (..., system, user) | user    | 문서의 언어입니다. system으로 설정하면 브라우저 언어를 자동으로 감지합니다. user로 설정하면 사용자가 지정한 언어를 적용합니다. |
| fileName   | String                                                                                        |         | 임베드 제목에 이 파일 이름을 표시합니다. 화면에만 표시되며 문서 메타데이터에는 영향을 주지 않습니다.                                    |

### 전체 화면 모드

| 값             | 초기 레이아웃 | 전환  | 브라우저/시스템 전체 화면 |
| ------------- | ------- | --- | -------------- |
| enabled       | 보통      | 예   | 사용자가 직접 켤 때    |
| layoutOnly    | 보통      | 예   | 안 함            |
| startInLayout | 전체 화면   | 예   | 안 함            |
| forced        | 전체 화면   | 아니요 | 안 함            |
| disabled      | 보통      | 아니요 | 안 함            |

## 메시지 전송

임베드에서는 브라우저의 `postMessage` 이벤트를 사용합니다. 바로 위의 부모 창만
명령을 보낼 수 있습니다. Butterfly는 리퍼러를 통해 부모 창의 HTTP(S) 출처를 고정합니다.
HTTP(S) 리퍼러가 없으면 처음으로 인식한 부모 창 명령의 출처를 사용합니다.
다른 창에서 보낸 메시지나 출처가 변경된 메시지는 무시됩니다.

브라우저가 리퍼러를 생략하면 편집기가 로드된 후
`getViewState` 같은 명령을 보내 알림을 활성화하세요. 파일 기반 Joplin 패널은
`"null"`로 표시되는 불투명한 출처를 가질 수도 있습니다. Butterfly는 HTTP(S) 출처가 고정되지 않은 경우에만
이 출처를 허용합니다. 이 경우 브라우저가 불투명한 출처를 이름으로 지정할 수 없으므로
문서 데이터를 포함한 응답은 대상 출처를 `*`로 설정하여
바로 위의 부모 창으로 전송됩니다.

iframe에 메시지를 보내려면
`iframe.contentWindow.postMessage({ type, message }, origin)`을 호출하세요. Butterfly는 부모 창에
같은 형식으로 메시지를 보냅니다.
`{ type: string, message?: unknown }`

[임베드 예제](/community/embed-example/)에서 iframe과
메시지를 주고받는 페이지를 직접 확인해 보세요.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed?save=true&editable=true&fileName=Example.bfly"
  width="100%"
  height="500"
></iframe>

<script>
  const butterflyOrigin = 'https://web.butterfly.linwood.dev';
  const butterfly = document.querySelector('#butterfly');

  function sendToButterfly(type, message) {
    butterfly.contentWindow.postMessage({ type, message }, butterflyOrigin);
  }

  window.addEventListener('message', (event) => {
    if (
      event.origin !== butterflyOrigin ||
      event.source !== butterfly.contentWindow
    ) {
      return;
    }

    const { type, message } = event.data ?? {};

    if (type === 'save') {
      const documentBytes = Array.from(message);
      console.log('Save requested by the embed', documentBytes);
    }

    if (type === 'exit') {
      const documentBytes = Array.from(message);
      console.log('Exit requested by the embed', documentBytes);
    }

    if (type === 'change') {
      console.log('Document changed', message);
    }

    if (type === 'getData') {
      console.log('Current document bytes', message);
    }

    if (type === 'getThumbnail') {
      // null means that the document has no captured thumbnail.
      console.log('Captured thumbnail', message);
    }

    if (type === 'render') {
      const image = new Image();
      image.src = `data:image/png;base64,${message}`;
      document.body.append(image);
    }

    if (type === 'renderSVG') {
      const preview = document.createElement('div');
      preview.innerHTML = message;
      document.body.append(preview);
    }
  });

  butterfly.addEventListener('load', () => {
    sendToButterfly('getData');

    // Omit camera and size fields to render the current visible canvas view.
    sendToButterfly('render', {
      renderBackground: true,
    });

    // Set the camera explicitly to render from the document origin instead.
    sendToButterfly('render', {
      x: 0,
      y: 0,
      width: 600,
      height: 400,
      scale: 1,
      rotation: 0,
      padding: { top: 0, right: 0, bottom: 0, left: 0 },
      renderBackground: true,
    });
  });
</script>
```

임베드에 문서 바이트를 불러오려면 바이트 값의 배열을 보내세요.

```javascript
sendToButterfly('setData', documentBytes);
```

보기 상태는 문서 바이트와 별개입니다. 같은 카메라 보기를 저장하고 복원하려면
`getViewState`를 요청하고 응답을 문서 바이트와 함께 저장하세요. 문서를 불러올 때
두 값을 모두 `setData`에 전달하세요.

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

두 값을 하나의 `setData` 메시지로 보내면 새 문서를 불러온 뒤
보기 상태가 적용됩니다. 문서를 교체하지 않고 현재 임베드의 시점을 이동하려면
`setViewState`를 사용하세요.

iframe을 새로고침하지 않고 현재 문서를 새 빈 문서로 바꾸려면
다음 메시지 중 하나를 보내세요.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## 이벤트

`window.addEventListener('message', ...)`으로 이벤트를 수신하세요.

### save

> 사용자가 저장 버튼을 클릭하면 `save` 이벤트가 발생합니다.

매개변수:

- `message`(유형 `List<int>`)는 문서 데이터입니다.

### exit

> 사용자가 종료 버튼을 클릭하면 `exit` 이벤트가 발생합니다.

매개변수:

- `message`(유형 `List<int>`)는 문서 데이터입니다.

### change

> 사용자가 문서를 변경하면 `change` 이벤트가 발생합니다.

매개변수:

- `message`(유형 `List<int>`)는 문서 데이터입니다.

### viewChange

> 카메라 위치, 배율 또는 회전 각도가 바뀌면 `viewChange` 이벤트가 발생합니다. 화면이 움직이는 동안에는 연속된 이벤트를 모아 마지막 이벤트만 전달합니다.

매개변수:

- `message`(유형 `Object`)는 현재 보기의 `{ x, y, zoom, rotation }`입니다.

## 메서드

`iframe.contentWindow.postMessage(...)`으로 메서드를 호출하세요. 데이터를 반환하는 메서드는
같은 `type`의 메시지로 응답합니다.

### getData

> `getData` 메서드는 문서 데이터를 반환합니다.

매개변수는 없습니다.
반환값: `List<int>`

### getViewState

> `getViewState` 메서드는 현재 카메라 보기를 반환합니다.

매개변수는 없습니다.
반환값: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` 메서드는 문서를 변경하지 않고 현재 카메라를 이동합니다.

매개변수:

- `viewState`(유형 `Object`)는 `{ x, y, zoom, rotation }`입니다. 모든 필드는 필수이며 유한한 숫자여야 합니다. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` 메서드는 캔버스를 렌더링하지 않고 문서에 저장된 미리 보기 이미지를 반환합니다.

Base64로 인코딩한 PNG를 받으려면 `"png"` 또는 `{ format: "png" }`을 전달하세요. 캡처한 PNG가 포함된 SVG를 받으려면
`"svg"` 또는 `{ format: "svg" }`을 전달하세요.
이 SVG는 래스터 이미지를 감싼 형식이며 벡터로 렌더링된 결과가 아닙니다. 문서에 캡처한 미리 보기 이미지가
없으면 응답은 `null`입니다. 현재 캔버스 화면을 내보내려면
`render` 또는 `renderSVG`를 사용하세요.

반환값: `String | null`

### setData

> `setData` 메서드는 문서를 교체합니다. `null`을 전달하면 새 빈 문서를 만듭니다.

매개변수:

- `data`(유형 `List<int> | { data: List<int>, viewState?: Object } | null`)에는 문서 바이트, 문서 바이트와 선택적 카메라 보기를 포함하는 객체 또는 초기화를 위한 `null`을 전달합니다. 보기 상태가 잘못되면 `error` 메시지를 반환하고 현재 문서를 그대로 유지합니다.

### reset

> `reset` 메서드는 현재 문서를 새 빈 문서로 바꿉니다.

매개변수는 없습니다.

### render

> `render` 메서드는 문서를 PNG 이미지로 렌더링합니다.

모든 매개변수는 선택 사항입니다. 카메라나 크기 매개변수를 생략하면 Butterfly는
현재 화면에 보이는 캔버스 영역을 내보냅니다. 문서 원점부터 내보내려면
원하는 출력 크기와 함께 `x: 0`, `y: 0`, `scale: 1`, `rotation: 0`을
설정하세요.

안쪽 여백을 추가하면 출력 크기가 늘어납니다. 최종 너비는 `width + left + right`이고
최종 높이는 `height + top + bottom`입니다.

`render`와 `renderSVG` 모두 카메라 설정,
크기 및 안쪽 여백에 유한한 숫자를 전달하세요. 너비, 높이, 배율은 0보다 커야 합니다.
옵션이 잘못되었거나 렌더링에 실패하면 `error` 이벤트를 반환합니다. `message.method`는 해당 명령을 나타내고
`message.message`는 문제를 설명합니다.

매개변수:

| 매개변수               | 유형        | 기본값         | 설명                                                                       |
| ------------------ | --------- | ----------- | ------------------------------------------------------------------------ |
| `x`                | `Number`  | 현재 보기의 x 좌표 | 내보낼 영역의 문서상 x 좌표입니다.                                     |
| `y`                | `Number`  | 현재 보기의 y 좌표 | 내보낼 영역의 문서상 y 좌표입니다.                                     |
| `width`            | `Number`  | 현재 표시 영역 너비 | 출력 너비(픽셀)입니다.                         |
| `height`           | `Number`  | 현재 표시 영역 높이 | 출력 높이(픽셀)입니다.                         |
| `scale`            | `Number`  | 현재 확대/축소 배율 | 내보낼 때 적용할 카메라 배율입니다.                                     |
| `rotation`         | `Number`  | 현재 회전 각도    | 카메라 회전 각도(라디안)입니다.                    |
| `padding`          | `Object`  | 모든 방향 `0`   | `top`, `right`, `bottom` 및 `left` 필드로 지정할 추가 출력 픽셀 수입니다. |
| `renderBackground` | `Boolean` | `true`      | 문서 배경을 포함할지 지정합니다.                                       |

반환값은 `String`(Base64로 인코딩한 이미지)입니다.

### renderSVG

> `renderSVG` 메서드는 문서를 SVG 이미지로 렌더링합니다.

`render`와 동일한 보기 매개변수를 선택적으로 지정할 수 있습니다. 생략하면 현재 화면에 보이는 캔버스 영역을 내보냅니다.
카메라에 항등 변환을 명시적으로 지정하면
문서 원점부터 내보냅니다.

매개변수:

| 매개변수               | 유형        | 기본값         | 설명                                                                       |
| ------------------ | --------- | ----------- | ------------------------------------------------------------------------ |
| `x`                | `Number`  | 현재 보기의 x 좌표 | 내보낼 영역의 문서상 x 좌표입니다.                                     |
| `y`                | `Number`  | 현재 보기의 y 좌표 | 내보낼 영역의 문서상 y 좌표입니다.                                     |
| `width`            | `Number`  | 현재 표시 영역 너비 | 출력 너비(픽셀)입니다.                         |
| `height`           | `Number`  | 현재 표시 영역 높이 | 출력 높이(픽셀)입니다.                         |
| `scale`            | `Number`  | 현재 확대/축소 배율 | 내보낼 때 적용할 카메라 배율입니다.                                     |
| `rotation`         | `Number`  | 현재 회전 각도    | 카메라 회전 각도(라디안)입니다.                    |
| `padding`          | `Object`  | 모든 방향 `0`   | `top`, `right`, `bottom` 및 `left` 필드로 지정할 추가 출력 픽셀 수입니다. |
| `renderBackground` | `Boolean` | `true`      | 문서 배경을 포함할지 지정합니다.                                       |

반환값: `String` (SVG)
