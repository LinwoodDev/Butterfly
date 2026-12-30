---
title: 埋め込み
---

埋め込みはあなたのウェブサイトにアプリを含める簡単な方法です。次のコードをウェブサイトに追加します。

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## オプション

| オプション      | タイプ                                                                                           | デフォルト   | 説明                                                            |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | ------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | 保存を有効にします。無効にすると終了ボタンだけが表示されます。                               |
| editable   | Boolean (true, false)                                                      | true    | 編集を有効にします。無効にすると、ドキュメントは読み取り専用になります                           |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | 全画面表示の動作を設定します。埋め込みからブラウザやシステムの全画面表示に自動で切り替わることはありません。        |
| language   | String (..., system, user) | user    | ドキュメントの言語です。システムの場合、言語はブラウザから検出されます。ユーザーの場合、言語はユーザーの好みに設定されます |
| fileName   | String                                                                                        |         | 埋め込みのタイトルにこのファイル名を表示します。表示のみの設定で、ドキュメントのメタデータは変更しません。         |

### 全画面モード

| 値             | 初期レイアウト | 切り替え | ブラウザまたはシステムの全画面表示 |
| ------------- | ------- | ---- | ----------------- |
| enabled       | 標準      | はい   | ユーザーが有効にしたとき      |
| layoutOnly    | 標準      | はい   | 一切なし              |
| startInLayout | 全画面     | はい   | 一切なし              |
| forced        | 全画面     | いいえ  | 一切なし              |
| disabled      | 標準      | いいえ  | 一切なし              |

## メッセージの送受信

埋め込みにはブラウザの `postMessage` イベントを使用します。コマンドを送信できるのは直接の親ウィンドウだけです。 Butterfly はリファラーから親の HTTP(S) オリジンを特定して固定します。HTTP(S) リファラーがない場合は、最初に認識した親からのコマンドを使います。他のウィンドウからのメッセージや、オリジンが変わった後のメッセージは無視されます。

ブラウザがリファラーを省略する場合は、エディターの読み込み後に `getViewState` などのコマンドを送信して通知を有効にしてください。ファイルを使う Joplin パネルでは、`"null"` と報告される不透明なオリジンが使われる場合もあります。 Butterfly がそのオリジンを受け入れるのは、HTTP(S) オリジンが固定されていない場合だけです。ブラウザは不透明なオリジンを名前で指定できないため、この場合はドキュメントデータを含む応答を、送信先オリジンを `*` にして直接の親ウィンドウへ送ります。

`iframe.contentWindow.postMessage({ type, message }, origin)` を使って iframe にメッセージを送信します。 Butterfly は同じ形式（`{ type: string, message?: unknown }`）で親ウィンドウにメッセージを返します。

iframe とのメッセージの送受信を実際に試せるページは[埋め込み例](/community/embed-example/)をご覧ください。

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

埋め込み先でドキュメントのバイト列を読み込むには、バイト値の配列を送信します。

```javascript
sendToButterfly('setData', documentBytes);
```

表示状態はドキュメントのバイト列とは別に管理されます。同じカメラの表示を保存して復元するには、`getViewState` を呼び出し、応答をバイト列と一緒に保存します。ドキュメントを読み込むときは、両方を `setData` に渡します。

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

1 つの `setData` メッセージで両方を送ると、置き換え先のドキュメントの読み込みが完了してから表示状態が適用されます。ドキュメントを置き換えずに埋め込みの表示位置を移動するには、`setViewState` を使用します。

iframe を再読み込みせずに現在のドキュメントを新しい空のドキュメントに置き換えるには、次のいずれかのメッセージを送信します。

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## イベント

`window.addEventListener('message', ...)` でイベントを監視します。

### save

> ユーザーが保存ボタンをクリックすると `save` イベントが発生します。

パラメータ:

- `message`（型は `List<int>`）にドキュメントのデータが入ります。

### exit

> ユーザーが終了ボタンをクリックすると `exit` イベントが発生します。

パラメータ:

- `message`（型は `List<int>`）にドキュメントのデータが入ります。

### change

> ユーザーがドキュメントを変更すると `change` イベントが発生します。

パラメータ:

- `message`（型は `List<int>`）にドキュメントのデータが入ります。

### viewChange

> カメラの位置、ズーム倍率、回転角度が変わると `viewChange` イベントが発生します。表示の移動中は連続するイベントがまとめられます。

パラメータ:

- `message`（型は `Object`）には現在の表示状態 `{ x, y, zoom, rotation }` が入ります。

## メソッド

`iframe.contentWindow.postMessage(...)` でメソッドを呼び出します。データを返すメソッドは、同じ `type` を持つ別のメッセージを送り返します。

### getData

> `getData` メソッドはドキュメントのデータを返します。

パラメータはありません。戻り値: `List<int>`

### getViewState

> `getViewState` メソッドは現在のカメラの表示状態を返します。

パラメータはありません。戻り値: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` メソッドはドキュメントを変更せずに現在のカメラを移動します。

パラメータ:

- `viewState`（型は `Object`）の値は `{ x, y, zoom, rotation }` です。すべてのフィールドが必須で、有限の数値を指定する必要があります。 Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` メソッドはキャンバスを描画せずに、ドキュメントに保存されたサムネイルを返します。

Base64 でエンコードした PNG を受け取るには、`"png"` または `{ format: "png" }` を渡します。保存された PNG を含む SVG を受け取るには、`"svg"` または `{ format: "svg" }` を渡します。この SVG はラスター画像を包んだもので、ベクター形式で描画したものではありません。ドキュメントにサムネイルが保存されていない場合、応答は `null` です。キャンバスの現在の表示範囲をエクスポートするには、`render` または `renderSVG` を使用します。

戻り値: `String | null`

### setData

> `setData` メソッドはドキュメントを置き換えます。`null` を渡すと新しい空のドキュメントを作成します。

パラメータ:

- `data`（型は `List<int> | { data: List<int>, viewState?: Object } | null`）には、ドキュメントのバイト列、バイト列と任意のカメラ表示状態を含むオブジェクト、またはリセット用の `null` を指定します。表示状態が無効な場合は `error` メッセージが返り、現在のドキュメントはそのまま残ります。

### reset

> `reset` メソッドは現在のドキュメントを新しい空のドキュメントに置き換えます。

パラメータはありません。

### render

> `render` メソッドはドキュメントを PNG 画像として描画します。

すべてのパラメーターは省略できます。カメラやサイズのパラメーターを省略すると、Butterfly はキャンバスの現在の表示範囲をエクスポートします。ドキュメントの原点からエクスポートするには、希望の出力サイズとともに `x: 0`、`y: 0`、`scale: 1`、`rotation: 0` を指定します。

余白を付けると出力サイズが大きくなります。最終的な幅は `width + left + right`、高さは `height + top + bottom` です。

`render` と `renderSVG` のどちらでも、カメラ設定、サイズ、余白には有限の数値を指定します。幅、高さ、倍率には 0 より大きい値を指定してください。オプションが無効な場合や描画に失敗した場合は `error` イベントが返ります。 `message.method` はコマンドを示し、`message.message` は問題の内容を説明します。

パラメータ:

| パラメーター             | タイプ       | デフォルト         | 説明                                                           |
| ------------------ | --------- | ------------- | ------------------------------------------------------------ |
| `x`                | `Number`  | 現在の表示範囲の x 座標 | エクスポートする表示範囲のドキュメント上での x 座標です。                               |
| `y`                | `Number`  | 現在の表示範囲の y 座標 | エクスポートする表示範囲のドキュメント上での y 座標です。                               |
| `width`            | `Number`  | 現在のビューポートの幅   | 出力の幅をピクセル単位で指定します。                                           |
| `height`           | `Number`  | 現在のビューポートの高さ  | 出力の高さをピクセル単位で指定します。                                          |
| `scale`            | `Number`  | 現在のズーム倍率      | エクスポート時に使うカメラのズーム倍率です。                                       |
| `rotation`         | `Number`  | 現在の回転角度       | カメラの回転角度をラジアン単位で指定します。                                       |
| `padding`          | `Object`  | 全辺 `0`        | `top`、`right`、`bottom`、`left` の各フィールドで出力の各辺に追加するピクセル数を指定します。 |
| `renderBackground` | `Boolean` | `true`        | ドキュメントの背景を含めるかどうかを指定します。                                     |

戻り値は `String`（Base64 でエンコードした画像）です。

### renderSVG

> `renderSVG` メソッドはドキュメントを SVG 画像として描画します。

`render` と同じ表示パラメーターを任意で指定できます。省略すると現在のキャンバスの表示範囲をエクスポートします。カメラに恒等変換を明示的に設定すると、ドキュメントの原点からエクスポートします。

パラメータ:

| パラメーター             | タイプ       | デフォルト         | 説明                                                           |
| ------------------ | --------- | ------------- | ------------------------------------------------------------ |
| `x`                | `Number`  | 現在の表示範囲の x 座標 | エクスポートする表示範囲のドキュメント上での x 座標です。                               |
| `y`                | `Number`  | 現在の表示範囲の y 座標 | エクスポートする表示範囲のドキュメント上での y 座標です。                               |
| `width`            | `Number`  | 現在のビューポートの幅   | 出力の幅をピクセル単位で指定します。                                           |
| `height`           | `Number`  | 現在のビューポートの高さ  | 出力の高さをピクセル単位で指定します。                                          |
| `scale`            | `Number`  | 現在のズーム倍率      | エクスポート時に使うカメラのズーム倍率です。                                       |
| `rotation`         | `Number`  | 現在の回転角度       | カメラの回転角度をラジアン単位で指定します。                                       |
| `padding`          | `Object`  | 全辺 `0`        | `top`、`right`、`bottom`、`left` の各フィールドで出力の各辺に追加するピクセル数を指定します。 |
| `renderBackground` | `Boolean` | `true`        | ドキュメントの背景を含めるかどうかを指定します。                                     |

戻り値: `String` (SVG)
