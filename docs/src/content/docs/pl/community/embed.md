---
title: Osadzony
---

Osadzanie jest prostym sposobem na włączenie aplikacji do Twojej strony internetowej.
Dodaj następujący kod do swojej strony internetowej:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opcje

| Opcja      | Typ                                                                                                      | Domyślny | Opis                                                                                                                                                                         |
| ---------- | -------------------------------------------------------------------------------------------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| zapisz     | Boolean (true, false)                                                                 | true     | Włącz zapisywanie. Jeśli wyłączone, wyświetlany będzie tylko przycisk wyjścia                                                                                |
| editable   | Boolean (true, false)                                                                 | true     | Włącz edycję. Jeśli wyłączone, dokument będzie tylko do odczytu                                                                                              |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)                         | enabled  | Skonfiguruj zachowanie w trybie pełnoekranowym. Zawartość osadzona nigdy nie pojawia się w przeglądarce lub systemie automatycznie w trybie pełnoekranowym   |
| język      | Ciąg znaków (..., system, użytkownik) | user     | Język dokumentu. Jeśli system, język zostanie wykryty z przeglądarki. Jeśli użytkownik, język zostanie ustawiony na preferencje użytkowników |
| fileName   | String                                                                                                   |          | Wyświetl nazwę tego pliku w tytule zawartości osadzonej. Jest to zmiana tylko wizualna i nie zmienia metadanych dokumentu                                    |

### Tryb pełnoekranowy

| Wartość       | Układ początkowy | Przełącznik | Przeglądarka/system w trybie pełnoekranowym |
| ------------- | ---------------- | ----------- | ------------------------------------------- |
| enabled       | Normalny         | Tak         | Po włączeniu przez użytkownika              |
| layoutOnly    | Normalny         | Tak         | Nigdy                                       |
| startInLayout | Pełny ekran      | Tak         | Nigdy                                       |
| forced        | Pełny ekran      | Nie         | Nigdy                                       |
| disabled      | Normalny         | Nie         | Nigdy                                       |

## Wiadomości

Zawartość osadzona używa eventów `postMessage` przeglądarki. Tylko bezpośrednie okno nadrzędne może
wysyłać polecenia. Butterfly pins the parent's HTTP(S) origin from the referrer or,
when the referrer is unavailable, the first parent message. With no referrer,
send a command such as `getViewState` before expecting automatic notifications.
Messages from other windows, changed parent origins, and opaque origins are
ignored. Send messages to the iframe with
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly sends
messages back to the parent window with the same shape:
`{ type: string, message?: unknown }`.

Zobacz [przykład zawartości osadzonej] (/community/embed-example/), aby zobaczyć stronę na żywo, która wysyła i nasłuchuje wiadomości od iframe.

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

Aby załadować bajty dokumentu do zawartości osadzonej, wyślij tablicę bajtów:

```javascript
sendToButterfly('setData', documentBytes);
```

Widok jest niezależny od bajtów dokumentu. Aby zapisać i przywrócić ten sam widok, poproś o `getViewState` i zapisz jego odpowiedź w bajtach. Przekaż do `setData` podczas ładowania dokumentu:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Sending both in one `setData` message applies the view after the replacement
document loads. To move the current embed without replacing its document, use
`setViewState` instead.

To replace the current document with a new blank document without reloading the
iframe, send either of these messages:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Wydarzenia

Listen for events with `window.addEventListener('message', ...)`.

### zapisz

> The `save` event is emitted when the user clicks the save button.

Parametry:

- `message` (Type `List<int>`): The data of the document.

### wyjście

> The `exit` event is emitted when the user clicks the exit button.

Parametry:

- `message` (Type `List<int>`): The data of the document.

### change

> Zdarzenie `change` jest emitowane, gdy użytkownik zmieni dokument.

Parametry:

- `message` (Type `List<int>`): The data of the document.

### viewChange

> Zdarzenie `viewChange` jest emitowane po zmianie pozycji kamery, powiększeniu lub obracaniu. Wydarzenia są debetowane, gdy widok się zmienia.

Parametry:

- `message` (Type `Object`): `{ x, y, zoom, rotation }` for the current view.

## Metody

Call methods with `iframe.contentWindow.postMessage(...)`. Methods that return
data send another message back with the same `type`.

### getData

> The `getData` method returns the data of the document.

Brak parametrów.
Returns: `List<int>`

### getViewState

> The `getViewState` method returns the current camera view.

Brak parametrów.
Returns: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin, `zoom` is a scale
between `0.1` and `10`, and `rotation` is in radians.

### setViewState

> The `setViewState` method moves the current camera without changing the document.

Parametry:

- `viewState` (Type `Object`): `{ x, y, zoom, rotation }`. All fields are required and must be finite numbers. Zoom must be between `0.1` and `10`.

### getThumbnail

> The `getThumbnail` method returns the document's captured thumbnail without rendering the canvas.

Pass `"png"` or `{ format: "png" }` to receive a Base64 encoded PNG. Pass
`"svg"` or `{ format: "svg" }` to receive an SVG containing the captured PNG.
The SVG is a raster image wrapper, not a vector rendering. If the document has
no captured thumbnail, the response is `null`. Use `render` or `renderSVG` to
export the current canvas view instead.

Returns: `String | null`

### setData

> The `setData` method replaces the document, or creates a new blank document when passed `null`.

Parametry:

- `data` (Type `List<int> | { data: List<int>, viewState?: Object } | null`): The document bytes, an object containing the bytes and an optional camera view, or `null` to reset it. Invalid view states return an `error` message and leave the current document in place.

### reset

> The `reset` method replaces the current document with a new blank document.

Brak parametrów.

### render

> The `render` method renders the document to a png image.

All parameters are optional. With no camera or size parameters, Butterfly
exports the current visible canvas view. To export from the document origin,
set `x: 0`, `y: 0`, `scale: 1`, and `rotation: 0` together with the desired
output size.

Padding expands the output dimensions: the final width is `width + left + right`
and the final height is `height + top + bottom`.

Parametry:

| Parameter          | Typ       | Domyślny                | Opis                                                                                        |
| ------------------ | --------- | ----------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Current view x          | Document x position of the exported view.                                   |
| `y`                | `Number`  | Current view y          | Document y position of the exported view.                                   |
| `width`            | `Number`  | Current viewport width  | Output width in pixels.                                                     |
| `height`           | `Number`  | Current viewport height | Output height in pixels.                                                    |
| `scale`            | `Number`  | Current zoom            | Camera zoom used for the export.                                            |
| `rotation`         | `Number`  | Current rotation        | Camera rotation in radians.                                                 |
| `padding`          | `Object`  | All sides `0`           | Extra output pixels added with `top`, `right`, `bottom`, and `left` fields. |
| `renderBackground` | `Boolean` | `true`                  | Whether to include the document background.                                 |

Returns: `String` (Base64 encoded image)

### renderSVG

> The `renderSVG` method renders the document to a svg image.

It accepts the same optional view parameters as `render`. Omitting them exports
the current visible canvas view; explicitly setting an identity camera exports
from the document origin.

Parametry:

| Parameter          | Typ       | Domyślny                | Opis                                                                                        |
| ------------------ | --------- | ----------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Current view x          | Document x position of the exported view.                                   |
| `y`                | `Number`  | Current view y          | Document y position of the exported view.                                   |
| `width`            | `Number`  | Current viewport width  | Output width in pixels.                                                     |
| `height`           | `Number`  | Current viewport height | Output height in pixels.                                                    |
| `scale`            | `Number`  | Current zoom            | Camera zoom used for the export.                                            |
| `rotation`         | `Number`  | Current rotation        | Camera rotation in radians.                                                 |
| `padding`          | `Object`  | All sides `0`           | Extra output pixels added with `top`, `right`, `bottom`, and `left` fields. |
| `renderBackground` | `Boolean` | `true`                  | Whether to include the document background.                                 |

Returns: `String` (SVG)
