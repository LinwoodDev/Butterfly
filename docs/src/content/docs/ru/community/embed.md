---
title: Встраивание
---

Встраивание - это простой способ включить приложение на ваш сайт.
Добавьте следующий код на ваш сайт:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Варианты

| Вариант    | Тип                                                                                           | По умолчанию | Описание                                                                                                                                                                                    |
| ---------- | --------------------------------------------------------------------------------------------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true         | Включить сохранение. Если отключено, будет показана только кнопка выхода                                                                                                    |
| editable   | Boolean (true, false)                                                      | true         | Включить редактирование. Если отключено, документ будет доступен только для чтения                                                                                          |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled      | Настройка полноэкранного режима. Встроенное приложение не переводит браузер или систему в полноэкранный режим автоматически.                                |
| language   | String (..., system, user) | user         | Язык документа. Если система, то язык будет обнаружен из браузера. Если пользователь, язык будет установлен в предпочтение пользователей                    |
| fileName   | String                                                                                        |              | Показывать это имя файла в заголовке встроенного приложения. Меняется только отображаемое имя. Метаданные документа остаются без изменений. |

### Полноэкранные режимы

| Значение      | Исходная компоновка | Переключатель | Полноэкранный режим браузера или системы |
| ------------- | ------------------- | ------------- | ---------------------------------------- |
| enabled       | Обычный             | Да            | Когда пользователь включит этот режим    |
| layoutOnly    | Обычный             | Да            | Никогда                                  |
| startInLayout | На весь экран       | Да            | Никогда                                  |
| forced        | На весь экран       | Нет           | Никогда                                  |
| disabled      | Обычный             | Нет           | Никогда                                  |

## Обмен сообщениями

Встроенное приложение использует события браузера `postMessage`. Отправлять команды может только непосредственное родительское окно. Butterfly фиксирует источник HTTP(S) родительского окна по адресу ссылающейся страницы. Если адрес HTTP(S) недоступен, источник определяется по первой распознанной команде родительского окна.
Сообщения от других окон или из изменившегося источника игнорируются.

Если браузер не передаёт адрес ссылающейся страницы, после загрузки редактора отправьте команду, например `getViewState`, чтобы включить уведомления. У панели Joplin, загружаемой из файла, источник также может быть непрозрачным и обозначаться как `"null"`. Butterfly принимает такой источник, только если источник HTTP(S) ещё не зафиксирован. В этом случае ответы, в том числе данные документа, отправляются непосредственному родительскому окну с целевым источником `*`, поскольку браузер не может указать непрозрачный источник по имени.

Отправляйте сообщения в iframe с помощью `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly отправляет сообщения обратно в родительское окно в том же формате: `{ type: string, message?: unknown }`.

В [примере встраивания](/community/embed-example/) показана действующая страница, которая отправляет сообщения в iframe и принимает их оттуда.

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

Чтобы загрузить данные документа во встроенное приложение, отправьте массив значений байтов:

```javascript
sendToButterfly('setData', documentBytes);
```

Параметры вида хранятся отдельно от байтов документа. Чтобы сохранить и восстановить положение камеры, вызовите `getViewState` и сохраните ответ вместе с байтами документа. При загрузке документа передайте и то и другое в `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Если отправить оба значения в одном сообщении `setData`, параметры вида применятся после загрузки нового документа. Чтобы переместить камеру во встроенном приложении без замены документа, используйте `setViewState`.

Чтобы заменить текущий документ новым пустым документом без перезагрузки iframe, отправьте одно из следующих сообщений:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## События

Используйте `window.addEventListener('message', ...)`, чтобы отслеживать события.

### save

> Событие `save` возникает, когда пользователь нажимает кнопку сохранения.

Параметры:

- `message` (тип `List<int>`): данные документа.

### exit

> Событие `exit` возникает, когда пользователь нажимает кнопку выхода.

Параметры:

- `message` (тип `List<int>`): данные документа.

### change

> Событие `change` возникает, когда пользователь изменяет документ.

Параметры:

- `message` (тип `List<int>`): данные документа.

### viewChange

> Событие `viewChange` возникает после изменения положения, масштаба или угла поворота камеры. При движении камеры отправка событий откладывается до паузы между изменениями.

Параметры:

- `message` (тип `Object`): `{ x, y, zoom, rotation }` для текущего вида.

## Методы

Вызывайте методы с помощью `iframe.contentWindow.postMessage(...)`. Методы, возвращающие данные, отправляют ответное сообщение с тем же значением `type`.

### getData

> Метод `getData` возвращает данные документа.

Нет параметров.
Возвращает: `List<int>`

### getViewState

> Метод `getViewState` возвращает текущие параметры камеры.

Нет параметров.
Возвращает: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Метод `setViewState` перемещает камеру без изменения документа.

Параметры:

- `viewState` (тип `Object`): `{ x, y, zoom, rotation }`. Все поля обязательны и должны содержать конечные числовые значения. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Метод `getThumbnail` возвращает сохранённую миниатюру документа без отрисовки холста.

Передайте `"png"` или `{ format: "png" }`, чтобы получить PNG в кодировке Base64. Передайте `"svg"` или `{ format: "svg" }`, чтобы получить SVG с сохранённым изображением PNG.
Полученный SVG содержит растровое изображение, которое не преобразуется в векторную графику. Если у документа нет сохранённой миниатюры, в ответ придёт `null`. Для экспорта текущего вида холста используйте `render` или `renderSVG`.

Возвращает: `String | null`

### setData

> Метод `setData` заменяет документ или создаёт новый пустой документ, если передать `null`.

Параметры:

- `data` (тип `List<int> | { data: List<int>, viewState?: Object } | null`): байты документа, объект с байтами документа и необязательными параметрами камеры или `null` для сброса документа. Если параметры вида некорректны, возвращается сообщение `error`, а текущий документ остаётся без изменений.

### reset

> Метод `reset` заменяет текущий документ новым пустым документом.

Нет параметров.

### render

> Метод `render` преобразует документ в изображение PNG.

Все параметры необязательны. Если не задать параметры камеры и размеры, Butterfly экспортирует видимую сейчас часть холста. Для экспорта от начала координат документа укажите `x: 0`, `y: 0`, `scale: 1` и `rotation: 0` вместе с нужными размерами результата.

Отступы увеличивают размеры результата: итоговая ширина равна `width + left + right`, а высота — `height + top + bottom`.

Для `render` и `renderSVG` задавайте параметры камеры, размеры и отступы конечными числами. Ширина, высота и масштаб должны быть больше нуля.
Если параметры некорректны или отрисовка не удалась, возвращается событие `error`. Поле `message.method` указывает команду, а `message.message` содержит описание проблемы.

Параметры:

| Параметр           | Тип       | По умолчанию                           | Описание                                                                                                       |
| ------------------ | --------- | -------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Текущая координата X области просмотра | Координата X экспортируемой области в документе.                                               |
| `y`                | `Number`  | Текущая координата Y области просмотра | Координата Y экспортируемой области в документе.                                               |
| `width`            | `Number`  | Текущая ширина области просмотра       | Ширина результата в пикселях.                                                                  |
| `height`           | `Number`  | Текущая высота области просмотра       | Высота результата в пикселях.                                                                  |
| `scale`            | `Number`  | Текущий масштаб                        | Масштаб камеры при экспорте.                                                                   |
| `rotation`         | `Number`  | Текущий угол поворота                  | Угол поворота камеры в радианах.                                                               |
| `padding`          | `Object`  | Со всех сторон `0`                     | Дополнительные пиксели по краям результата, заданные полями `top`, `right`, `bottom` и `left`. |
| `renderBackground` | `Boolean` | `true`                                 | Включать ли фон документа.                                                                     |

Возвращаемое значение: `String` (изображение в кодировке Base64)

### renderSVG

> Метод `renderSVG` преобразует документ в изображение SVG.

Метод принимает те же необязательные параметры вида, что и `render`. Если их не задать, будет экспортирована видимая часть холста. Если явно задать камеру без смещения и поворота с единичным масштабом, экспорт начнётся от начала координат документа.

Параметры:

| Параметр           | Тип       | По умолчанию                           | Описание                                                                                                       |
| ------------------ | --------- | -------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Текущая координата X области просмотра | Координата X экспортируемой области в документе.                                               |
| `y`                | `Number`  | Текущая координата Y области просмотра | Координата Y экспортируемой области в документе.                                               |
| `width`            | `Number`  | Текущая ширина области просмотра       | Ширина результата в пикселях.                                                                  |
| `height`           | `Number`  | Текущая высота области просмотра       | Высота результата в пикселях.                                                                  |
| `scale`            | `Number`  | Текущий масштаб                        | Масштаб камеры при экспорте.                                                                   |
| `rotation`         | `Number`  | Текущий угол поворота                  | Угол поворота камеры в радианах.                                                               |
| `padding`          | `Object`  | Со всех сторон `0`                     | Дополнительные пиксели по краям результата, заданные полями `top`, `right`, `bottom` и `left`. |
| `renderBackground` | `Boolean` | `true`                                 | Включать ли фон документа.                                                                     |

Возвращает: `String` (SVG)
