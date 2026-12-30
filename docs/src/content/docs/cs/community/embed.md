---
title: Vložit
---

Vložením aplikaci snadno přidáte na svůj web.
Přidejte na web následující kód:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Možnosti

| Možnost    | Typ                                                                                           | Výchozí | Popis                                                                                                                                                     |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | Povolit ukládání. Po vypnutí se zobrazí jen tlačítko pro ukončení.                                                        |
| editable   | Boolean (true, false)                                                      | true    | Povolit úpravy. Po vypnutí bude dokument jen pro čtení.                                                                   |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | Nastavení režimu celé obrazovky. Vložený editor nikdy automaticky nezapne režim celé obrazovky prohlížeče ani systému.    |
| language   | String (..., system, user) | user    | Jazyk dokumentu. Hodnota system převezme jazyk prohlížeče. Hodnota user použije jazyk zvolený uživatelem. |
| fileName   | String                                                                                        |         | Zobrazí název souboru v záhlaví vloženého editoru. Jde jen o zobrazení, metadata dokumentu zůstávají beze změny.          |

### Režimy celé obrazovky

| Hodnota       | Počáteční rozložení | Přepínač | Celá obrazovka prohlížeče nebo systému |
| ------------- | ------------------- | -------- | -------------------------------------- |
| enabled       | Normální            | Ano      | Když uživatel funkci zapne             |
| layoutOnly    | Normální            | Ano      | Nikdy                                  |
| startInLayout | Celá obrazovka      | Ano      | Nikdy                                  |
| forced        | Celá obrazovka      | Ne       | Nikdy                                  |
| disabled      | Normální            | Ne       | Nikdy                                  |

## Zasílání zpráv

Vložený editor používá události `postMessage` v prohlížeči. Příkazy může posílat jen bezprostředně nadřazené okno. Butterfly určí a zafixuje původ HTTP(S) nadřazeného okna podle odkazující adresy, případně podle prvního rozpoznaného příkazu z tohoto okna, pokud adresa HTTP(S) chybí.
Zprávy z jiných oken nebo se změněným původem se ignorují.

Pokud prohlížeč adresu neuvádí, po načtení editoru zapněte oznámení odesláním příkazu jako `getViewState`. Panel Joplin načtený ze souboru může mít i neprůhledný původ označený `"null"`. Butterfly ho přijme jen tehdy, pokud není zafixován původ HTTP(S). Odpovědi včetně dat dokumentu pak míří do bezprostředně nadřazeného okna s cílovým původem `*`, protože prohlížeč neumí neprůhledný původ adresovat jménem.

Zprávy do iframe posílejte pomocí `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly odpovídá nadřazenému oknu zprávou ve stejném formátu: `{ type: string, message?: unknown }`.

V [ukázce vložení](/community/embed-example/) uvidíte stránku, která posílá zprávy do iframe a naslouchá jeho odpovědím.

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

Pro načtení dokumentu do vloženého editoru pošlete pole bajtů:

```javascript
sendToButterfly('setData', documentBytes);
```

Pohled je oddělený od bajtů dokumentu. Pro uložení a obnovení pohledu kamery zavolejte `getViewState` a uložte odpověď spolu s bajty. Při načítání dokumentu předejte obojí metodě `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Odesláním obojího v jedné zprávě `setData` použijete pohled po načtení nového dokumentu. K posunu vloženého pohledu bez nahrazení dokumentu použijte `setViewState`.

Chcete-li aktuální dokument nahradit prázdným bez opětovného načtení iframe, pošlete jednu z těchto zpráv:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Události

Událostem naslouchejte pomocí `window.addEventListener('message', ...)`.

### save

> Událost `save` se vyvolá po kliknutí na tlačítko pro uložení.

Parametry:

- `message` (typ `List<int>`): data dokumentu.

### exit

> Událost `exit` se vyvolá po kliknutí na tlačítko pro ukončení.

Parametry:

- `message` (typ `List<int>`): data dokumentu.

### change

> Událost `change` se vyvolá, když uživatel změní dokument.

Parametry:

- `message` (typ `List<int>`): data dokumentu.

### viewChange

> Událost `viewChange` se vyvolá po změně polohy, přiblížení nebo otočení kamery. Při pohybu se události seskupují a odesílají po krátké prodlevě.

Parametry:

- `message` (typ `Object`): `{ x, y, zoom, rotation }` pro aktuální pohled.

## Metody

Metody volejte pomocí `iframe.contentWindow.postMessage(...)`. Metody vracející data odpoví další zprávou se stejnou hodnotou `type`.

### getData

> Metoda `getData` vrací data dokumentu.

Bez parametrů.
Vrací: `List<int>`

### getViewState

> Metoda `getViewState` vrací aktuální pohled kamery.

Bez parametrů.
Vrací: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoda `setViewState` posune kameru bez změny dokumentu.

Parametry:

- `viewState` (typ `Object`): `{ x, y, zoom, rotation }`. Všechna pole jsou povinná a musí obsahovat konečná čísla. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoda `getThumbnail` vrací zachycenou miniaturu dokumentu bez vykreslení plátna.

Předáním `"png"` nebo `{ format: "png" }` získáte PNG kódované v Base64. Předáním `"svg"` nebo `{ format: "svg" }` získáte SVG obsahující zachycené PNG.
SVG obsahuje rastrový obrázek bez převodu na vektorovou grafiku. Pokud dokument nemá zachycenou miniaturu, odpověď je `null`. Pro export aktuálního pohledu na plátno použijte `render` nebo `renderSVG`.

Vrací: `String | null`

### setData

> Metoda `setData` nahradí dokument nebo při předání `null` vytvoří nový prázdný dokument.

Parametry:

- `data` (typ `List<int> | { data: List<int>, viewState?: Object } | null`): bajty dokumentu, objekt s bajty a volitelným pohledem kamery nebo `null` pro obnovení výchozího stavu. Neplatný stav pohledu vrátí zprávu `error` a ponechá dokument beze změny.

### reset

> Metoda `reset` nahradí aktuální dokument novým prázdným dokumentem.

Bez parametrů.

### render

> Metoda `render` vykreslí dokument jako obrázek PNG.

Všechny parametry jsou volitelné. Bez parametrů kamery a rozměrů Butterfly exportuje právě viditelnou část plátna. Pro export od počátku dokumentu nastavte `x: 0`, `y: 0`, `scale: 1` a `rotation: 0` spolu s požadovanými rozměry.

Odsazení zvětší výstupní rozměry. Výsledná šířka je `width + left + right` a výška `height + top + bottom`.

U `render` i `renderSVG` předávejte pro nastavení kamery, rozměry a odsazení konečná čísla. Šířka, výška a měřítko musí být větší než nula.
Neplatné volby nebo neúspěšné vykreslení vrátí událost `error`. Pole `message.method` označuje příkaz a `message.message` popisuje problém.

Parametry:

| Parametr           | Typ       | Výchozí                          | Popis                                                                               |
| ------------------ | --------- | -------------------------------- | ----------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuální souřadnice x pohledu    | Souřadnice x exportovaného pohledu v dokumentu.                     |
| `y`                | `Number`  | Aktuální souřadnice y pohledu    | Souřadnice y exportovaného pohledu v dokumentu.                     |
| `width`            | `Number`  | Aktuální šířka zobrazené oblasti | Výstupní šířka v pixelech.                                          |
| `height`           | `Number`  | Aktuální výška zobrazené oblasti | Výstupní výška v pixelech.                                          |
| `scale`            | `Number`  | Aktuální přiblížení              | Přiblížení kamery při exportu.                                      |
| `rotation`         | `Number`  | Aktuální otočení                 | Otočení kamery v radiánech.                                         |
| `padding`          | `Object`  | Všechny strany `0`               | Pixely navíc přidané pomocí polí `top`, `right`, `bottom` a `left`. |
| `renderBackground` | `Boolean` | `true`                           | Zda zahrnout pozadí dokumentu.                                      |

Vrací: `String` (obrázek kódovaný v Base64)

### renderSVG

> Metoda `renderSVG` vykreslí dokument jako obrázek SVG.

Přijímá stejné volitelné parametry pohledu jako `render`. Bez nich se exportuje viditelná část plátna. Výslovné nastavení jednotkové transformace kamery zahájí export od počátku dokumentu.

Parametry:

| Parametr           | Typ       | Výchozí                          | Popis                                                                               |
| ------------------ | --------- | -------------------------------- | ----------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuální souřadnice x pohledu    | Souřadnice x exportovaného pohledu v dokumentu.                     |
| `y`                | `Number`  | Aktuální souřadnice y pohledu    | Souřadnice y exportovaného pohledu v dokumentu.                     |
| `width`            | `Number`  | Aktuální šířka zobrazené oblasti | Výstupní šířka v pixelech.                                          |
| `height`           | `Number`  | Aktuální výška zobrazené oblasti | Výstupní výška v pixelech.                                          |
| `scale`            | `Number`  | Aktuální přiblížení              | Přiblížení kamery při exportu.                                      |
| `rotation`         | `Number`  | Aktuální otočení                 | Otočení kamery v radiánech.                                         |
| `padding`          | `Object`  | Všechny strany `0`               | Pixely navíc přidané pomocí polí `top`, `right`, `bottom` a `left`. |
| `renderBackground` | `Boolean` | `true`                           | Zda zahrnout pozadí dokumentu.                                      |

Vrací: `String` (SVG)
