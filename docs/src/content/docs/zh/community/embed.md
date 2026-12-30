---
title: 嵌入
---

嵌入是一种简单的方式，可以在您的网站中包含应用程序。添加以下代码到您的网站：

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## 备选方案

| 选项         | 类型                                                                                            | 默认设置    | 描述                                      |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | --------------------------------------- |
| save       | 布尔值(true，false)                                                            | true    | 启用保存。如果禁用，只显示退出按钮                       |
| editable   | 布尔值(true，false)                                                            | true    | 启用编辑。如果禁用，文档将只读                         |
| fullScreen | 字符串（enabled、layoutOnly、startInLayout、forced、disabled）                                         | enabled | 配置全屏模式的行为。嵌入式编辑器不会自动进入浏览器或系统的全屏模式。      |
| language   | String (..., system, user) | user    | 文件所用语文。如果系统从浏览器中检测到该语言。如果用户，语言将设置为用户首选项 |
| fileName   | 字符串                                                                                           |         | 在嵌入式编辑器标题中显示此文件名。仅影响显示，不会更改文档元数据。       |

### 全屏模式

| 值             | 初始布局 | 切换 | 浏览器或系统全屏模式 |
| ------------- | ---- | -- | ---------- |
| enabled       | 普通的  | 是  | 用户启用时      |
| layoutOnly    | 普通的  | 是  | 从不         |
| startInLayout | 全屏   | 是  | 从不         |
| forced        | 全屏   | 否  | 从不         |
| disabled      | 普通的  | 否  | 从不         |

## 消息传递

嵌入式编辑器使用浏览器的 `postMessage` 事件。只有直接父窗口才能发送命令。 Butterfly 根据来源网址固定父窗口的 HTTP(S) 源。若无 HTTP(S) 来源网址，则使用识别到的第一条父窗口命令的源。来自其他窗口或源已更改的消息会被忽略。

如果浏览器省略来源网址，请在编辑器加载后发送 `getViewState` 等命令以启用通知。从文件加载的 Joplin 面板也可能使用不透明源，显示为 `"null"`。只有尚未固定 HTTP(S) 源时，Butterfly 才接受这种源。在这种情况下，包含文档数据在内的回复会以 `*` 为目标源发送到直接父窗口，因为浏览器无法按名称指定不透明源。

使用 `iframe.contentWindow.postMessage({ type, message }, origin)` 向 iframe 发送消息。 Butterfly 以相同格式向父窗口发回消息：`{ type: string, message?: unknown }`。

请查看[嵌入示例](/community/embed-example/)，了解网页如何向 iframe 发送消息并监听其回复。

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

要将文档字节载入嵌入式编辑器，请发送字节值数组：

```javascript
sendToButterfly('setData', documentBytes);
```

视图与文档字节数据彼此独立。要保存和恢复同一相机视图，请调用 `getViewState` 并将返回值与文档字节一起保存。加载文档时，将两者一并传给 `setData`：

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

在同一条 `setData` 消息中发送两者，系统便会在新文档加载后应用该视图。要移动当前嵌入视图并保留原文档，请使用 `setViewState`。

要在不重新加载 iframe 的情况下将当前文档替换为空白文档，请发送以下任一消息：

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## 事件

使用 `window.addEventListener('message', ...)` 监听事件。

### save

> 用户点击保存按钮时会触发 `save` 事件。

参数：

- `message`（类型 `List<int>`）：文档数据。

### exit

> 用户点击退出按钮时会触发 `exit` 事件。

参数：

- `message`（类型 `List<int>`）：文档数据。

### change

> 用户修改文档时会触发 `change` 事件。

参数：

- `message`（类型 `List<int>`）：文档数据。

### viewChange

> 相机位置、缩放比例或旋转角度发生变化后会触发 `viewChange` 事件。视图移动期间会对事件进行防抖处理。

参数：

- `message`（类型 `Object`）：当前视图的 `{ x, y, zoom, rotation }`。

## 方法

使用 `iframe.contentWindow.postMessage(...)` 调用方法。返回数据的方法会发回另一条 `type` 相同的消息。

### getData

> `getData` 方法返回文档数据。

没有参数。返回值: `List<int>`

### getViewState

> `getViewState` 方法返回当前相机视图。

没有参数。返回值: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` 方法移动当前相机，不会更改文档。

参数：

- `viewState`（类型 `Object`）：`{ x, y, zoom, rotation }`。所有字段均为必填项，且必须为有限数值。 Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` 方法返回已截取的文档缩略图，无需渲染画布。

传入 `"png"` 或 `{ format: "png" }` 可获取 Base64 编码的 PNG。传入 `"svg"` 或 `{ format: "svg" }` 可获取包含所截取 PNG 的 SVG。此 SVG 只是封装了位图，并未将其转换为矢量图。如果文档没有已截取的缩略图，则返回 `null`。要导出画布当前视图，请使用 `render` 或 `renderSVG`。

返回值: `String | null`

### setData

> `setData` 方法会替换文档。传入 `null` 时会创建新的空白文档。

参数：

- `data`（类型 `List<int> | { data: List<int>, viewState?: Object } | null`）：文档字节、包含字节和可选相机视图的对象，或用于重置文档的 `null`。视图状态无效时，会返回 `error` 消息并保留当前文档。

### reset

> `reset` 方法会将当前文档替换为新的空白文档。

没有参数。

### render

> `render` 方法将文档渲染为 PNG 图像。

所有参数均为可选。如果不指定相机或尺寸参数，Butterfly 会导出画布当前可见的部分。要从文档原点开始导出，请设置 `x: 0`、`y: 0`、`scale: 1` 和 `rotation: 0`，并指定输出尺寸。

内边距会增加输出尺寸。最终宽度为 `width + left + right`，高度为 `height + top + bottom`。

调用 `render` 或 `renderSVG` 时，相机设置、尺寸和内边距都必须传入有限数值。宽度、高度和缩放比例必须大于零。选项无效或渲染失败时会返回 `error` 事件。其中 `message.method` 指明命令，`message.message` 描述问题。

参数：

| 参数                 | 类型        | 默认设置       | 描述                                                  |
| ------------------ | --------- | ---------- | --------------------------------------------------- |
| `x`                | `Number`  | 当前视图的 x 坐标 | 导出视图在文档中的 x 坐标。                                     |
| `y`                | `Number`  | 当前视图的 y 坐标 | 导出视图在文档中的 y 坐标。                                     |
| `width`            | `Number`  | 当前视口宽度     | 输出宽度，单位为像素。                                         |
| `height`           | `Number`  | 当前视口高度     | 输出高度，单位为像素。                                         |
| `scale`            | `Number`  | 当前缩放比例     | 导出时使用的相机缩放比例。                                       |
| `rotation`         | `Number`  | 当前旋转角度     | 相机旋转角度，单位为弧度。                                       |
| `padding`          | `Object`  | 四边均为 `0`   | 通过 `top`、`right`、`bottom` 和 `left` 字段指定输出时额外增加的像素数。 |
| `renderBackground` | `Boolean` | `true`     | 是否包含文档背景。                                           |

返回值：`String`（Base64 编码的图像）

### renderSVG

> `renderSVG` 方法将文档渲染为 SVG 图像。

支持与 `render` 相同的可选视图参数。省略这些参数时会导出画布当前的可见部分。将相机显式设为单位变换时，则从文档原点开始导出。

参数：

| 参数                 | 类型        | 默认设置       | 描述                                                  |
| ------------------ | --------- | ---------- | --------------------------------------------------- |
| `x`                | `Number`  | 当前视图的 x 坐标 | 导出视图在文档中的 x 坐标。                                     |
| `y`                | `Number`  | 当前视图的 y 坐标 | 导出视图在文档中的 y 坐标。                                     |
| `width`            | `Number`  | 当前视口宽度     | 输出宽度，单位为像素。                                         |
| `height`           | `Number`  | 当前视口高度     | 输出高度，单位为像素。                                         |
| `scale`            | `Number`  | 当前缩放比例     | 导出时使用的相机缩放比例。                                       |
| `rotation`         | `Number`  | 当前旋转角度     | 相机旋转角度，单位为弧度。                                       |
| `padding`          | `Object`  | 四边均为 `0`   | 通过 `top`、`right`、`bottom` 和 `left` 字段指定输出时额外增加的像素数。 |
| `renderBackground` | `Boolean` | `true`     | 是否包含文档背景。                                           |

返回值: `String` (SVG)
