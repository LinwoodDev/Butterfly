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

| Opcja      | Typ                                                                                           | Domyślny | Opis                                                                                                                                                                         |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | Włącz zapisywanie. Jeśli wyłączone, wyświetlany będzie tylko przycisk wyjścia                                                                                |
| editable   | Boolean (true, false)                                                      | true     | Włącz edycję. Jeśli wyłączone, dokument będzie tylko do odczytu                                                                                              |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Skonfiguruj zachowanie w trybie pełnoekranowym. Zawartość osadzona nigdy nie pojawia się w przeglądarce lub systemie automatycznie w trybie pełnoekranowym   |
| language   | String (..., system, user) | user     | Język dokumentu. Jeśli system, język zostanie wykryty z przeglądarki. Jeśli użytkownik, język zostanie ustawiony na preferencje użytkowników |
| fileName   | String                                                                                        |          | Wyświetl nazwę tego pliku w tytule zawartości osadzonej. Jest to zmiana tylko wizualna i nie zmienia metadanych dokumentu                                    |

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
wysyłać polecenia. Butterfly ustala źródło HTTP(S) okna nadrzędnego na podstawie adresu odsyłającego lub, jeśli brak adresu HTTP(S), pierwszego rozpoznanego polecenia z tego okna.
Komunikaty z innych okien lub ze zmienionych źródeł są ignorowane.

Jeśli przeglądarka pomija adres odsyłający, po wczytaniu edytora wyślij polecenie takie jak `getViewState`, aby włączyć powiadomienia. Panel Joplin wczytany z pliku może też mieć nieprzejrzyste źródło oznaczone jako `"null"`. Butterfly akceptuje takie źródło tylko wtedy, gdy nie ustalono źródła HTTP(S). Odpowiedzi wraz z danymi dokumentu trafiają wtedy do bezpośredniego okna nadrzędnego z wartością `*` jako źródłem docelowym, bo przeglądarka nie może wskazać nieprzejrzystego źródła po nazwie.

Wysyłaj komunikaty do iframe za pomocą `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly odsyła komunikaty do okna nadrzędnego w tym samym formacie: `{ type: string, message?: unknown }`.

W [przykładzie osadzania](/community/embed-example/) zobaczysz działającą stronę, która wysyła wiadomości do ramki iframe i odbiera wiadomości z niej.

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

Wysłanie obu w jednym komunikacie `setData` stosuje widok po wczytaniu nowego dokumentu. Aby przesunąć osadzony widok bez zastępowania dokumentu, użyj `setViewState`.

Aby zastąpić bieżący dokument nowym, pustym dokumentem bez ponownego ładowania iframe, wyślij jeden z komunikatów:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Wydarzenia

Nasłuchuj zdarzeń za pomocą `window.addEventListener('message', ...)`.

### save

> Zdarzenie `save` jest wysyłane po kliknięciu przycisku zapisu.

Parametry:

- `message` (typ `List<int>`): dane dokumentu.

### exit

> Zdarzenie `exit` jest wysyłane po kliknięciu przycisku wyjścia.

Parametry:

- `message` (typ `List<int>`): dane dokumentu.

### change

> Zdarzenie `change` jest emitowane, gdy użytkownik zmieni dokument.

Parametry:

- `message` (typ `List<int>`): dane dokumentu.

### viewChange

> Zdarzenie `viewChange` jest emitowane po zmianie pozycji kamery, powiększeniu lub obracaniu. Wydarzenia są debetowane, gdy widok się zmienia.

Parametry:

- `message` (typ `Object`): `{ x, y, zoom, rotation }` dla bieżącego widoku.

## Metody

Wywołuj metody za pomocą `iframe.contentWindow.postMessage(...)`. Metody zwracające dane odsyłają nowy komunikat z tym samym polem `type`.

### getData

> Metoda `getData` zwraca dane dokumentu.

Brak parametrów.
Zwraca: `List<int>`

### getViewState

> Metoda `getViewState` zwraca bieżący widok kamery.

Brak parametrów.
Zwraca: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoda `setViewState` przesuwa kamerę bez zmiany dokumentu.

Parametry:

- `viewState` (typ `Object`): `{ x, y, zoom, rotation }`. Wszystkie pola są wymagane i muszą zawierać liczby skończone. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoda `getThumbnail` zwraca zapisaną miniaturę dokumentu bez renderowania płótna.

Przekaż `"png"` lub `{ format: "png" }`, aby otrzymać PNG zakodowany w Base64. Przekaż `"svg"` lub `{ format: "svg" }`, aby otrzymać SVG z przechwyconym obrazem PNG.
SVG zawiera obraz rastrowy bez przekształcenia w grafikę wektorową. Jeśli dokument nie ma zapisanej miniatury, odpowiedzią jest `null`. Aby wyeksportować bieżący widok płótna, użyj `render` lub `renderSVG`.

Zwraca: `String | null`

### setData

> Metoda `setData` zastępuje dokument, a po przekazaniu `null` tworzy pusty dokument.

Parametry:

- `data` (typ `List<int> | { data: List<int>, viewState?: Object } | null`): bajty dokumentu, obiekt zawierający bajty i opcjonalny widok kamery lub `null`, aby zresetować dokument. Nieprawidłowy stan widoku zwraca komunikat `error` i pozostawia bieżący dokument bez zmian.

### reset

> Metoda `reset` zastępuje bieżący dokument nowym, pustym dokumentem.

Brak parametrów.

### render

> Metoda `render` renderuje dokument jako obraz PNG.

Wszystkie parametry są opcjonalne. Bez parametrów kamery ani rozmiaru Butterfly eksportuje widoczny fragment płótna. Aby eksportować od początku dokumentu, ustaw `x: 0`, `y: 0`, `scale: 1` i `rotation: 0` oraz żądany rozmiar wynikowy.

Marginesy zwiększają rozmiar wyniku. Końcowa szerokość to `width + left + right`, a wysokość to `height + top + bottom`.

W `render` i `renderSVG` podaj liczby skończone dla ustawień kamery, wymiarów i marginesów. Szerokość, wysokość i skala muszą być większe od zera.
Nieprawidłowe opcje lub błąd renderowania powodują zwrócenie zdarzenia `error`. `message.method` wskazuje polecenie, a `message.message` opisuje problem.

Parametry:

| Parametr           | Typ       | Domyślny                     | Opis                                                                                   |
| ------------------ | --------- | ---------------------------- | -------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Bieżąca współrzędna x widoku | Pozycja x eksportowanego widoku w dokumencie.                          |
| `y`                | `Number`  | Bieżąca współrzędna y widoku | Pozycja y eksportowanego widoku w dokumencie.                          |
| `width`            | `Number`  | Bieżąca szerokość widoku     | Szerokość wyniku w pikselach.                                          |
| `height`           | `Number`  | Bieżąca wysokość widoku      | Wysokość wyniku w pikselach.                                           |
| `scale`            | `Number`  | Bieżące powiększenie         | Powiększenie kamery używane przy eksporcie.                            |
| `rotation`         | `Number`  | Bieżący obrót                | Obrót kamery w radianach.                                              |
| `padding`          | `Object`  | Wszystkie strony `0`         | Dodatkowe piksele dodane przez pola `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                       | Czy uwzględnić tło dokumentu.                                          |

Zwraca: `String` (obraz zakodowany w Base64)

### renderSVG

> Metoda `renderSVG` renderuje dokument jako obraz SVG.

Przyjmuje te same opcjonalne parametry widoku co `render`. Bez nich eksportowany jest widoczny fragment płótna. Jawne ustawienie transformacji jednostkowej kamery rozpoczyna eksport od początku dokumentu.

Parametry:

| Parametr           | Typ       | Domyślny                     | Opis                                                                                   |
| ------------------ | --------- | ---------------------------- | -------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Bieżąca współrzędna x widoku | Pozycja x eksportowanego widoku w dokumencie.                          |
| `y`                | `Number`  | Bieżąca współrzędna y widoku | Pozycja y eksportowanego widoku w dokumencie.                          |
| `width`            | `Number`  | Bieżąca szerokość widoku     | Szerokość wyniku w pikselach.                                          |
| `height`           | `Number`  | Bieżąca wysokość widoku      | Wysokość wyniku w pikselach.                                           |
| `scale`            | `Number`  | Bieżące powiększenie         | Powiększenie kamery używane przy eksporcie.                            |
| `rotation`         | `Number`  | Bieżący obrót                | Obrót kamery w radianach.                                              |
| `padding`          | `Object`  | Wszystkie strony `0`         | Dodatkowe piksele dodane przez pola `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                       | Czy uwzględnić tło dokumentu.                                          |

Zwraca: `String` (SVG)
