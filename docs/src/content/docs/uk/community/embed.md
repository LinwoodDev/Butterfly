---
title: Вбудовування
---

Вбудовування — простий спосіб додати застосунок на ваш сайт.
Додайте на сайт такий код:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Параметри

| Параметр   | Тип                                                                                           | Типово  | Опис                                                                                                                                                                               |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | Дозволити збереження. Якщо вимкнено, відображатиметься лише кнопка виходу                                                                                          |
| editable   | Boolean (true, false)                                                      | true    | Дозволити редагування. Якщо вимкнено, документ можна буде лише читати                                                                                              |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | Налаштувати поведінку повноекранного режиму. Вбудовані застосунки ніколи не вмикають повноекранний режим браузера чи системи автоматично                           |
| language   | String (..., system, user) | user    | Мова документа. Якщо вказано system, мова визначається за налаштуваннями браузера. Якщо вказано user, використовується мова, яку вибрав користувач |
| fileName   | String                                                                                        |         | Показувати цю назву файлу в заголовку вбудованого застосунку. Це впливає лише на відображення й не змінює метаданих документа                                      |

### Повноекранні режими

| Значення      | Початкове компонування | Перемикач | Повноекранний режим браузера або системи |
| ------------- | ---------------------- | --------- | ---------------------------------------- |
| enabled       | Нормальний             | Так       | Коли користувач увімкне                  |
| layoutOnly    | Нормальний             | Так       | Ніколи                                   |
| startInLayout | На весь екран          | Так       | Ніколи                                   |
| forced        | На весь екран          | Ні        | Ніколи                                   |
| disabled      | Нормальний             | Ні        | Ніколи                                   |

## Обмін повідомленнями

Вбудований застосунок використовує події `postMessage` браузера. Лише безпосереднє батьківське вікно може
надсилати команди. Butterfly фіксує HTTP(S)-походження батьківського вікна за адресою джерела переходу або,
якщо HTTP(S)-адреса недоступна, за першою розпізнаною командою батьківського вікна.
Повідомлення з інших вікон або зі зміненим походженням ігноруються.

Якщо браузер не передає джерело переходу, надішліть команду на кшталт `getViewState`
після завантаження редактора, щоб увімкнути сповіщення. Панель Joplin на основі файлу
також може мати непрозоре походження, яке позначається як `"null"`. Butterfly приймає
таке походження, лише якщо HTTP(S)-походження ще не зафіксовано. У такому разі відповіді,
зокрема дані документа, надходять безпосередньому батьківському вікну з цільовим походженням `*`,
оскільки браузер не може адресувати непрозоре походження за назвою.

Надсилайте повідомлення до iframe за допомогою
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly надсилає повідомлення
у відповідь батьківському вікну в тому ж форматі:
`{ type: string, message?: unknown }`.

У [прикладі вбудовування](/community/embed-example/) можна побачити сторінку, яка надсилає
повідомлення до iframe й отримує їх звідти.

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

Щоб завантажити байти документа у вбудований застосунок, надішліть масив байтових значень:

```javascript
sendToButterfly('setData', documentBytes);
```

Стан перегляду зберігається окремо від байтів документа. Щоб зберегти й відновити той самий
ракурс камери, викличте `getViewState` і збережіть відповідь разом із байтами. Передайте
обидва значення в `setData` під час завантаження документа:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Якщо надіслати обидва значення в одному повідомленні `setData`, стан перегляду буде застосовано після завантаження
нового документа. Щоб перемістити область перегляду у вбудованому застосунку без заміни документа, скористайтеся
`setViewState`.

Щоб замінити поточний документ новим порожнім документом без перезавантаження
iframe, надішліть одне з цих повідомлень:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Події

Щоб відстежувати події, використовуйте `window.addEventListener('message', ...)`.

### save

> Подія `save` виникає, коли користувач натискає кнопку збереження.

Параметри:

- `message` (тип `List<int>`) — дані документа.

### exit

> Подія `exit` виникає, коли користувач натискає кнопку виходу.

Параметри:

- `message` (тип `List<int>`) — дані документа.

### change

> Подія `change` виникає, коли користувач змінює документ.

Параметри:

- `message` (тип `List<int>`) — дані документа.

### viewChange

> Подія `viewChange` виникає після зміни положення, масштабу чи кута повороту камери. Під час руху області перегляду послідовні події об’єднуються із затримкою.

Параметри:

- `message` (тип `Object`) — `{ x, y, zoom, rotation }` для поточного вигляду.

## Методи

Викликайте методи за допомогою `iframe.contentWindow.postMessage(...)`. Методи, що повертають
дані, надсилають у відповідь ще одне повідомлення з тим самим значенням `type`.

### getData

> Метод `getData` повертає дані документа.

Без параметрів.
Повертає: `List<int>`

### getViewState

> Метод `getViewState` повертає поточний стан камери.

Без параметрів.
Повертає: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Метод `setViewState` переміщує камеру, не змінюючи документа.

Параметри:

- `viewState` (тип `Object`) — `{ x, y, zoom, rotation }`. Усі поля обов’язкові й мають містити скінченні числа. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Метод `getThumbnail` повертає збережену мініатюру документа без відтворення полотна.

Передайте `"png"` або `{ format: "png" }`, щоб отримати PNG у кодуванні Base64. Передайте
`"svg"` або `{ format: "svg" }`, щоб отримати SVG зі збереженим зображенням PNG.
SVG слугує оболонкою для растрового зображення й не містить векторного відтворення. Якщо в документі
немає збереженої мініатюри, відповідь буде `null`. Щоб натомість
експортувати поточний вигляд полотна, скористайтеся `render` або `renderSVG`.

Повертає: `String | null`

### setData

> Метод `setData` замінює документ або створює новий порожній документ, якщо передати `null`.

Параметри:

- `data` (тип `List<int> | { data: List<int>, viewState?: Object } | null`) — байти документа, об’єкт із байтами й необов’язковим станом камери або `null` для скидання. Якщо стан перегляду некоректний, повертається повідомлення `error`, а поточний документ залишається без змін.

### reset

> Метод `reset` замінює поточний документ новим порожнім.

Без параметрів.

### render

> Метод `render` відтворює документ як зображення PNG.

Усі параметри необов’язкові. Якщо не вказати параметри камери або розміру, Butterfly
експортує поточну видиму частину полотна. Щоб експортувати від початку координат документа,
задайте `x: 0`, `y: 0`, `scale: 1` і `rotation: 0` разом із бажаним
розміром результату.

Відступи збільшують розміри результату. Підсумкова ширина становить `width + left + right`,
а висота — `height + top + bottom`.

Для `render` і `renderSVG` передавайте скінченні числа в параметрах камери,
розмірів і відступів. Ширина, висота й масштаб мають бути більшими за нуль.
За некоректних параметрів або невдалого відтворення повертається подія `error`. Її поле `message.method`
вказує на команду, а `message.message` описує проблему.

Параметри:

| Параметр           | Тип       | Типово                           | Опис                                                                                          |
| ------------------ | --------- | -------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Поточна координата x             | Положення експортованої області вздовж осі x документа.                       |
| `y`                | `Number`  | Поточна координата y             | Положення експортованої області вздовж осі y документа.                       |
| `width`            | `Number`  | Поточна ширина області перегляду | Ширина результату в пікселях.                                                 |
| `height`           | `Number`  | Поточна висота області перегляду | Висота результату в пікселях.                                                 |
| `scale`            | `Number`  | Поточний масштаб                 | Масштаб камери для експорту.                                                  |
| `rotation`         | `Number`  | Поточний кут повороту            | Кут повороту камери в радіанах.                                               |
| `padding`          | `Object`  | З усіх боків `0`                 | Додаткові пікселі на виході, задані полями `top`, `right`, `bottom` і `left`. |
| `renderBackground` | `Boolean` | `true`                           | Чи додавати фон документа.                                                    |

Повертає `String` (зображення в кодуванні Base64)

### renderSVG

> Метод `renderSVG` відтворює документ як зображення SVG.

Приймає такі самі необов’язкові параметри перегляду, що й `render`. Якщо пропустити їх, експортується
поточна видима частина полотна. Якщо явно задати одиничне перетворення камери, експорт почнеться
від початку координат документа.

Параметри:

| Параметр           | Тип       | Типово                           | Опис                                                                                          |
| ------------------ | --------- | -------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Поточна координата x             | Положення експортованої області вздовж осі x документа.                       |
| `y`                | `Number`  | Поточна координата y             | Положення експортованої області вздовж осі y документа.                       |
| `width`            | `Number`  | Поточна ширина області перегляду | Ширина результату в пікселях.                                                 |
| `height`           | `Number`  | Поточна висота області перегляду | Висота результату в пікселях.                                                 |
| `scale`            | `Number`  | Поточний масштаб                 | Масштаб камери для експорту.                                                  |
| `rotation`         | `Number`  | Поточний кут повороту            | Кут повороту камери в радіанах.                                               |
| `padding`          | `Object`  | З усіх боків `0`                 | Додаткові пікселі на виході, задані полями `top`, `right`, `bottom` і `left`. |
| `renderBackground` | `Boolean` | `true`                           | Чи додавати фон документа.                                                    |

Повертає: `String` (SVG)
