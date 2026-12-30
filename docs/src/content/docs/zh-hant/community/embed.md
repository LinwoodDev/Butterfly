---
title: 嵌入
---

透過嵌入功能，您可以輕鬆地將應用程式加入網站。請在網站加入以下程式碼：

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## 選項

| 選項         | 類型                                                   | 預設值     | 說明                                                 |
| ---------- | ---------------------------------------------------- | ------- | -------------------------------------------------- |
| save       | 布林值（true、false）                                      | true    | 啟用儲存功能。停用時只會顯示離開按鈕。                                |
| editable   | 布林值（true、false）                                      | true    | 啟用編輯功能。停用時只能閱讀文件。                                  |
| fullScreen | 字串（enabled、layoutOnly、startInLayout、forced、disabled） | enabled | 設定全螢幕模式的行為。嵌入式編輯器不會自動進入瀏覽器或系統的全螢幕模式。               |
| language   | 字串（…、system、user）                                    | user    | 文件語言。設為 system 時，會自動偵測瀏覽器語言。設為 user 時，會採用使用者偏好的語言。 |
| fileName   | 字串                                                   |         | 在嵌入式編輯器標題中顯示此檔名。僅影響顯示，不會變更文件的中繼資料。                 |

### 全螢幕模式

| 值             | 初始版面配置 | 切換 | 瀏覽器或系統全螢幕模式 |
| ------------- | ------ | -- | ----------- |
| enabled       | 標準     | 是  | 使用者啟用時      |
| layoutOnly    | 標準     | 是  | 永不          |
| startInLayout | 全螢幕    | 是  | 永不          |
| forced        | 全螢幕    | 否  | 永不          |
| disabled      | 標準     | 否  | 永不          |

## 訊息傳遞

嵌入式編輯器使用瀏覽器的 `postMessage` 事件。只有直接父視窗才能傳送指令。 Butterfly 會依參照網址固定父視窗的 HTTP(S) 來源。若沒有 HTTP(S) 參照網址，則使用辨識到的第一個父視窗指令的來源。系統會忽略來自其他視窗或來源已變更的訊息。

若瀏覽器省略參照網址，請在編輯器載入後傳送 `getViewState` 等指令以啟用通知。從檔案載入的 Joplin 面板也可能使用不透明來源，顯示為 `"null"`。只有尚未固定 HTTP(S) 來源時，Butterfly 才會接受這種來源。在這種情況下，包含文件資料在內的回覆會以 `*` 為目標來源傳送至直接父視窗，因為瀏覽器無法依名稱指定不透明來源。

使用 `iframe.contentWindow.postMessage({ type, message }, origin)` 將訊息傳送至 iframe。 Butterfly 以相同格式將訊息傳回父視窗：`{ type: string, message?: unknown }`。

請查看[嵌入範例](/community/embed-example/)，瞭解網頁如何向 iframe 傳送訊息並監聽回覆。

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

若要將文件位元組載入嵌入式編輯器，請傳送位元組值陣列：

```javascript
sendToButterfly('setData', documentBytes);
```

檢視狀態和文件位元組資料彼此獨立。若要儲存並還原相同的相機畫面，請呼叫 `getViewState`，將傳回值和文件位元組一併儲存。載入文件時，將兩者一併傳給 `setData`：

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

在同一則 `setData` 訊息中傳送兩者，系統便會在新文件載入後套用該檢視狀態。若要移動目前的嵌入畫面並保留原始文件，請使用 `setViewState`。

若要在不重新載入 iframe 的情況下將目前文件換成空白文件，請傳送下列任一訊息：

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## 事件

使用 `window.addEventListener('message', ...)` 監聽事件。

### save

> 使用者按下儲存按鈕時會觸發 `save` 事件。

參數:

- `message`（型別 `List<int>`）：文件資料。

### exit

> 使用者按下離開按鈕時會觸發 `exit` 事件。

參數:

- `message`（型別 `List<int>`）：文件資料。

### change

> 使用者修改文件時會觸發 `change` 事件。

參數:

- `message`（型別 `List<int>`）：文件資料。

### viewChange

> 相機位置、縮放比例或旋轉角度變更後會觸發 `viewChange` 事件。畫面移動時會合併連續事件，待移動暫停後再送出。

參數:

- `message`（型別 `Object`）：目前檢視狀態的 `{ x, y, zoom, rotation }`。

## 方法

使用 `iframe.contentWindow.postMessage(...)` 呼叫方法。會傳回資料的方法會回傳另一則 `type` 相同的訊息。

### getData

> `getData` 方法會傳回文件資料。

無參數。傳回值: `List<int>`

### getViewState

> `getViewState` 方法會傳回目前的相機檢視狀態。

無參數。傳回值: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` 方法會移動目前的相機，不會變更文件。

參數:

- `viewState`（型別 `Object`）：`{ x, y, zoom, rotation }`。所有欄位皆為必填，且必須是有限數值。 Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` 方法會傳回已擷取的文件縮圖，無須算繪畫布。

傳入 `"png"` 或 `{ format: "png" }` 可取得以 Base64 編碼的 PNG。傳入 `"svg"` 或 `{ format: "svg" }` 可取得包含所擷取 PNG 的 SVG。此 SVG 僅封裝點陣圖，並未將它轉換為向量圖。若文件未擷取縮圖，則傳回 `null`。若要匯出畫布目前的畫面，請使用 `render` 或 `renderSVG`。

傳回值: `String | null`

### setData

> `setData` 方法會取代文件。傳入 `null` 時會建立新的空白文件。

參數:

- `data`（型別 `List<int> | { data: List<int>, viewState?: Object } | null`）：文件位元組、包含位元組和選用相機檢視狀態的物件，或用來重設文件的 `null`。檢視狀態無效時，會傳回 `error` 訊息並保留目前的文件。

### reset

> `reset` 方法會將目前文件換成新的空白文件。

無參數。

### render

> `render` 方法會將文件算繪成 PNG 影像。

所有參數皆為選填。若未指定相機或尺寸參數，Butterfly 會匯出畫布目前可見的部分。若要從文件原點開始匯出，請設定 `x: 0`、`y: 0`、`scale: 1` 和 `rotation: 0`，並指定輸出尺寸。

內距會增加輸出尺寸。最終寬度為 `width + left + right`，高度為 `height + top + bottom`。

呼叫 `render` 或 `renderSVG` 時，相機設定、尺寸和內距都必須傳入有限數值。寬度、高度和縮放比例必須大於零。選項無效或算繪失敗時會傳回 `error` 事件。其中 `message.method` 指明指令，`message.message` 說明問題。

參數:

| 參數                 | 類型        | 預設值          | 說明                                                  |
| ------------------ | --------- | ------------ | --------------------------------------------------- |
| `x`                | `Number`  | 目前檢視範圍的 x 座標 | 匯出範圍在文件中的 x 座標。                                     |
| `y`                | `Number`  | 目前檢視範圍的 y 座標 | 匯出範圍在文件中的 y 座標。                                     |
| `width`            | `Number`  | 目前可視區域的寬度    | 輸出寬度，以像素為單位。                                        |
| `height`           | `Number`  | 目前可視區域的高度    | 輸出高度，以像素為單位。                                        |
| `scale`            | `Number`  | 目前縮放比例       | 匯出時使用的相機縮放比例。                                       |
| `rotation`         | `Number`  | 目前旋轉角度       | 相機旋轉角度，以弧度為單位。                                      |
| `padding`          | `Object`  | 四邊皆為 `0`     | 透過 `top`、`right`、`bottom` 和 `left` 欄位指定輸出時額外增加的像素數。 |
| `renderBackground` | `Boolean` | `true`       | 是否包含文件背景。                                           |

傳回值：`String`（以 Base64 編碼的影像）

### renderSVG

> `renderSVG` 方法會將文件算繪成 SVG 影像。

支援與 `render` 相同的選用檢視參數。省略這些參數時會匯出畫布目前可見的部分。將相機明確設為恆等變換時，則從文件原點開始匯出。

參數:

| 參數                 | 類型        | 預設值          | 說明                                                  |
| ------------------ | --------- | ------------ | --------------------------------------------------- |
| `x`                | `Number`  | 目前檢視範圍的 x 座標 | 匯出範圍在文件中的 x 座標。                                     |
| `y`                | `Number`  | 目前檢視範圍的 y 座標 | 匯出範圍在文件中的 y 座標。                                     |
| `width`            | `Number`  | 目前可視區域的寬度    | 輸出寬度，以像素為單位。                                        |
| `height`           | `Number`  | 目前可視區域的高度    | 輸出高度，以像素為單位。                                        |
| `scale`            | `Number`  | 目前縮放比例       | 匯出時使用的相機縮放比例。                                       |
| `rotation`         | `Number`  | 目前旋轉角度       | 相機旋轉角度，以弧度為單位。                                      |
| `padding`          | `Object`  | 四邊皆為 `0`     | 透過 `top`、`right`、`bottom` 和 `left` 欄位指定輸出時額外增加的像素數。 |
| `renderBackground` | `Boolean` | `true`       | 是否包含文件背景。                                           |

傳回值: `String` (SVG)
