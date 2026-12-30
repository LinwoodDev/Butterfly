---
title: Beágyazás
---

Beágyazással egyszerűen beillesztheti az alkalmazást a webhelyébe.
Adja hozzá a következő kódot a webhelyéhez:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Beállítások

| Beállítás  | Típus                                                                                         | Alapértelmezett | Leírás                                                                                                                                                                     |
| ---------- | --------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true            | A mentés engedélyezése. Ha letiltja, csak a kilépés gomb jelenik meg                                                                                       |
| editable   | Boolean (true, false)                                                      | true            | A szerkesztés engedélyezése. Ha letiltja, a dokumentum csak olvasható lesz                                                                                 |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled         | A teljes képernyős mód működésének beállítása. A beágyazott alkalmazás soha nem vált automatikusan a böngésző vagy a rendszer teljes képernyős módjára     |
| language   | String (..., system, user) | user            | A dokumentum nyelve. A system értéknél a böngésző nyelve lesz érvényes. A user értéknél a felhasználó által választott nyelv lesz érvényes |
| fileName   | String                                                                                        |                 | Ez a fájlnév jelenjen meg a beágyazott alkalmazás címsorában. Csak a megjelenítésre hat, a dokumentum metaadatait nem módosítja                            |

### Teljes képernyős módok

| Érték         | Kezdeti elrendezés | Kapcsoló | A böngésző vagy a rendszer teljes képernyős módja |
| ------------- | ------------------ | -------- | ------------------------------------------------- |
| enabled       | Normál             | Igen     | Ha a felhasználó bekapcsolja                      |
| layoutOnly    | Normál             | Igen     | Soha                                              |
| startInLayout | Teljes képernyő    | Igen     | Soha                                              |
| forced        | Teljes képernyő    | Nem      | Soha                                              |
| disabled      | Normál             | Nem      | Soha                                              |

## Üzenetküldés

A beágyazott alkalmazás a böngésző `postMessage` eseményeit használja. Csak a közvetlen szülőablak
küldhet parancsokat. A Butterfly a hivatkozó cím alapján rögzíti a szülőablak HTTP(S)-eredetét.
Ha nincs HTTP(S) hivatkozó cím, az első felismert szülőablak-parancs eredetét használja.
A más ablakokból vagy megváltozott eredetből érkező üzeneteket figyelmen kívül hagyja.

Ha a böngésző kihagyja a hivatkozó címet, a szerkesztő betöltése után küldjön egy parancsot, például `getViewState` parancsot
az értesítések engedélyezéséhez. Egy fájlalapú Joplin-panel
eredete átlátszatlan is lehet, amit a böngésző `"null"` értékkel jelez. A Butterfly csak akkor fogadja el
ezt az eredetet, ha nincs rögzített HTTP(S)-eredet. Ilyenkor a válaszok,
a dokumentumadatokat is beleértve, `*` céleredettel jutnak el a közvetlen szülőablakhoz,
mert a böngésző nem tud név szerint megcímezni egy átlátszatlan eredetet.

Az iframe-nek így küldhet üzenetet:
`iframe.contentWindow.postMessage({ type, message }, origin)`. A Butterfly ugyanilyen formátumú üzeneteket küld
vissza a szülőablaknak:
`{ type: string, message?: unknown }`.

A [beágyazási példában](/community/embed-example/) egy működő oldal küld
üzeneteket az iframe-nek, és figyeli a tőle érkező üzeneteket.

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

A dokumentum bájtjainak betöltéséhez küldje el a bájtértékek tömbjét a beágyazott alkalmazásnak:

```javascript
sendToButterfly('setData', documentBytes);
```

A nézet elkülönül a dokumentum bájtjaitól. Ha ugyanazt a kameranézetet szeretné menteni és visszaállítani,
hívja meg a `getViewState` metódust, és tárolja a választ a bájtokkal együtt. A dokumentum betöltésekor
mindkettőt adja át a `setData` metódusnak:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Ha mindkettőt egyetlen `setData` üzenetben küldi el, a nézet az új
dokumentum betöltése után lép érvénybe. Ha a beágyazott nézetet a dokumentum cseréje nélkül szeretné mozgatni, használja
a `setViewState` metódust.

Ha az iframe újratöltése nélkül szeretné új, üres dokumentumra cserélni az aktuálisat,
küldje el az alábbi üzenetek egyikét:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Események

Az eseményeket a `window.addEventListener('message', ...)` hívással figyelheti.

### save

> A `save` esemény akkor következik be, amikor a felhasználó a mentés gombra kattint.

Paraméterek:

- `message` (típus: `List<int>`): a dokumentum adatai.

### exit

> Az `exit` esemény akkor következik be, amikor a felhasználó a kilépés gombra kattint.

Paraméterek:

- `message` (típus: `List<int>`): a dokumentum adatai.

### change

> A `change` esemény akkor következik be, amikor a felhasználó módosítja a dokumentumot.

Paraméterek:

- `message` (típus: `List<int>`): a dokumentum adatai.

### viewChange

> A `viewChange` esemény a kamera helyzetének, nagyításának vagy elforgatásának módosulása után következik be. A nézet mozgatása közben a rendszer összevonja a gyorsan egymást követő eseményeket.

Paraméterek:

- `message` (típus: `Object`): az aktuális nézet `{ x, y, zoom, rotation }` értékei.

## Metódusok

A metódusokat a `iframe.contentWindow.postMessage(...)` hívással érheti el. Az adatokat visszaadó
metódusok egy új üzenetben válaszolnak, azonos `type` értékkel.

### getData

> A `getData` metódus a dokumentum adatait adja vissza.

Nincsenek paraméterek.
Visszatérési érték: `List<int>`

### getViewState

> A `getViewState` metódus az aktuális kameranézetet adja vissza.

Nincsenek paraméterek.
Visszatérési érték: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> A `setViewState` metódus a dokumentum módosítása nélkül mozgatja az aktuális kamerát.

Paraméterek:

- `viewState` (típus: `Object`): `{ x, y, zoom, rotation }`. Minden mező kötelező, és csak véges számot tartalmazhat. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> A `getThumbnail` metódus a vászon kirajzolása nélkül adja vissza a dokumentum rögzített bélyegképét.

Base64-kódolású PNG lekéréséhez adja át a `"png"` vagy a `{ format: "png" }` értéket. A rögzített PNG-t tartalmazó SVG lekéréséhez adja át
az `"svg"` vagy a `{ format: "svg" }` értéket.
Az SVG raszterképet tartalmaz, a kép nem alakul át vektorgrafikává. Ha a dokumentumhoz
nincs rögzített bélyegkép, a válasz `null`. A vászon aktuális nézetének
exportálásához használja a `render` vagy a `renderSVG` metódust.

Visszatérési érték: `String | null`

### setData

> A `setData` metódus lecseréli a dokumentumot, `null` érték átadásakor pedig új, üres dokumentumot hoz létre.

Paraméterek:

- `data` (típus: `List<int> | { data: List<int>, viewState?: Object } | null`): a dokumentum bájtjai, a bájtokat és opcionálisan egy kameranézetet tartalmazó objektum, vagy alaphelyzetbe állításhoz `null`. Érvénytelen nézetállapot esetén a válasz `error` üzenet, az aktuális dokumentum pedig változatlan marad.

### reset

> A `reset` metódus új, üres dokumentumra cseréli az aktuálisat.

Nincsenek paraméterek.

### render

> A `render` metódus PNG-képként rajzolja ki a dokumentumot.

Minden paraméter megadása választható. Ha nem ad meg kamera- vagy méretparamétereket, a Butterfly
a vászon éppen látható részét exportálja. A dokumentum origójából induló exportáláshoz
adja meg az `x: 0`, `y: 0`, `scale: 1` és `rotation: 0` értékeket, valamint a kívánt
kimeneti méretet.

A belső margók növelik a kimeneti méretet. A végleges szélesség `width + left + right`,
a végleges magasság `height + top + bottom`.

A `render` és a `renderSVG` esetén is véges számokat adjon meg a kamerabeállításokhoz,
méretekhez és belső margókhoz. A szélességnek, a magasságnak és a méretaránynak nullánál nagyobbnak kell lennie.
Érvénytelen beállítás vagy sikertelen kirajzolás esetén `error` esemény érkezik. Az esemény `message.method` mezője
azonosítja a parancsot, a `message.message` pedig leírja a problémát.

Paraméterek:

| Paraméter          | Típus     | Alapértelmezett                        | Leírás                                                                                           |
| ------------------ | --------- | -------------------------------------- | ------------------------------------------------------------------------------------------------ |
| `x`                | `Number`  | Az aktuális nézet x koordinátája       | Az exportált nézet x koordinátája a dokumentumban.                               |
| `y`                | `Number`  | Az aktuális nézet y koordinátája       | Az exportált nézet y koordinátája a dokumentumban.                               |
| `width`            | `Number`  | A látható terület jelenlegi szélessége | A kimenet szélessége képpontban.                                                 |
| `height`           | `Number`  | A látható terület jelenlegi magassága  | A kimenet magassága képpontban.                                                  |
| `scale`            | `Number`  | Jelenlegi nagyítás                     | Az exportáláskor használt kameranagyítás.                                        |
| `rotation`         | `Number`  | Jelenlegi elforgatás                   | A kamera elforgatása radiánban.                                                  |
| `padding`          | `Object`  | Minden oldalon `0`                     | A kimenethez a `top`, `right`, `bottom` és `left` mezőkkel hozzáadott képpontok. |
| `renderBackground` | `Boolean` | `true`                                 | Tartalmazza-e a kimenet a dokumentum hátterét.                                   |

Visszatérési érték: `String` (Base64-kódolású kép)

### renderSVG

> A `renderSVG` metódus SVG-képként rajzolja ki a dokumentumot.

Ugyanazokat a választható nézetparamétereket fogadja el, mint a `render`. Ha elhagyja őket, a vászon
éppen látható része kerül a kimenetbe. Ha a kamerához egységtranszformációt állít be, az exportálás
a dokumentum origójából indul.

Paraméterek:

| Paraméter          | Típus     | Alapértelmezett                        | Leírás                                                                                           |
| ------------------ | --------- | -------------------------------------- | ------------------------------------------------------------------------------------------------ |
| `x`                | `Number`  | Az aktuális nézet x koordinátája       | Az exportált nézet x koordinátája a dokumentumban.                               |
| `y`                | `Number`  | Az aktuális nézet y koordinátája       | Az exportált nézet y koordinátája a dokumentumban.                               |
| `width`            | `Number`  | A látható terület jelenlegi szélessége | A kimenet szélessége képpontban.                                                 |
| `height`           | `Number`  | A látható terület jelenlegi magassága  | A kimenet magassága képpontban.                                                  |
| `scale`            | `Number`  | Jelenlegi nagyítás                     | Az exportáláskor használt kameranagyítás.                                        |
| `rotation`         | `Number`  | Jelenlegi elforgatás                   | A kamera elforgatása radiánban.                                                  |
| `padding`          | `Object`  | Minden oldalon `0`                     | A kimenethez a `top`, `right`, `bottom` és `left` mezőkkel hozzáadott képpontok. |
| `renderBackground` | `Boolean` | `true`                                 | Tartalmazza-e a kimenet a dokumentum hátterét.                                   |

Visszatérési érték: `String` (SVG)
