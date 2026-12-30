---
title: Încorporează
---

Prin încorporare poți integra cu ușurință aplicația în site-ul tău.
Adaugă următorul cod pe site:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opţiuni

| Opţiune    | Tip                                                                                           | Implicit | Descriere                                                                                                                                                                     |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | Activează salvarea. Dacă opțiunea este dezactivată, apare doar butonul de ieșire                                                                              |
| editable   | Boolean (true, false)                                                      | true     | Activează editarea. Dacă opțiunea este dezactivată, documentul poate fi doar citit                                                                            |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Configurează comportamentul în modul ecran complet. Aplicația încorporată nu activează niciodată automat modul ecran complet al browserului sau al sistemului |
| language   | String (..., system, user) | user     | Limba documentului. Cu valoarea system, limba este detectată din browser. Cu valoarea user, se folosește limba preferată a utilizatorului     |
| fileName   | String                                                                                        |          | Afișează acest nume de fișier în titlul aplicației încorporate. Are doar rol vizual și nu schimbă metadatele documentului                                     |

### Moduri de ecran complet

| Valoare       | Aspect inițial | Comutator | Ecran complet în browser sau în sistem |
| ------------- | -------------- | --------- | -------------------------------------- |
| enabled       | Normală        | Da        | Când utilizatorul activează opțiunea   |
| layoutOnly    | Normală        | Da        | Niciodată                              |
| startInLayout | Ecran complet  | Da        | Niciodată                              |
| forced        | Ecran complet  | Nu        | Niciodată                              |
| disabled      | Normală        | Nu        | Niciodată                              |

## Mesagerie

Aplicația încorporată folosește evenimentele `postMessage` ale browserului. Doar fereastra părinte directă poate
trimite comenzi. Butterfly fixează originea HTTP(S) a ferestrei părinte pe baza adresei de referință sau,
în lipsa unei adrese HTTP(S), a primei comenzi recunoscute de la fereastra părinte.
Mesajele de la alte ferestre sau de la origini care s-au schimbat sunt ignorate.

Dacă browserul omite adresa de referință, trimite o comandă precum `getViewState`
după încărcarea editorului pentru a activa notificările. Un panou Joplin încărcat dintr-un fișier
poate avea și o origine opacă, raportată drept `"null"`. Butterfly acceptă
această origine doar dacă nu a fost fixată nicio origine HTTP(S). În acest caz, răspunsurile,
inclusiv datele documentului, ajung la fereastra părinte directă cu originea țintă `*`,
deoarece browserul nu poate indica o origine opacă după nume.

Trimite mesaje către iframe folosind
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly trimite
mesaje înapoi ferestrei părinte în același format:
`{ type: string, message?: unknown }`.

Vezi [exemplul de încorporare](/community/embed-example/) pentru o pagină interactivă care trimite
mesaje către iframe și ascultă mesajele primite de la acesta.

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

Pentru a încărca octeții unui document în aplicația încorporată, trimite un tablou cu valorile octeților:

```javascript
sendToButterfly('setData', documentBytes);
```

Vizualizarea este separată de octeții documentului. Pentru a salva și a restabili aceeași
vizualizare a camerei, apelează `getViewState` și salvează răspunsul împreună cu octeții. Transmite-le
pe ambele metodei `setData` la încărcarea documentului:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Dacă trimiți ambele valori într-un singur mesaj `setData`, vizualizarea se aplică după încărcarea
noului document. Pentru a muta vizualizarea în aplicația încorporată fără a înlocui documentul, folosește
`setViewState`.

Pentru a înlocui documentul curent cu un document gol fără a reîncărca
iframe-ul, trimite oricare dintre mesajele următoare:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Evenimente

Ascultă evenimentele cu `window.addEventListener('message', ...)`.

### save

> Evenimentul `save` este emis când utilizatorul apasă butonul de salvare.

Parametrii:

- `message` (tip `List<int>`): datele documentului.

### exit

> Evenimentul `exit` este emis când utilizatorul apasă butonul de ieșire.

Parametrii:

- `message` (tip `List<int>`): datele documentului.

### change

> Evenimentul `change` este emis când utilizatorul modifică documentul.

Parametrii:

- `message` (tip `List<int>`): datele documentului.

### viewChange

> Evenimentul `viewChange` este emis după modificarea poziției, a zoomului sau a rotației camerei. În timpul deplasării vizualizării, evenimentele succesive sunt grupate.

Parametrii:

- `message` (tip `Object`): `{ x, y, zoom, rotation }` pentru vizualizarea curentă.

## Metode

Apelează metodele cu `iframe.contentWindow.postMessage(...)`. Metodele care returnează
date trimit un mesaj de răspuns cu aceeași valoare pentru `type`.

### getData

> Metoda `getData` returnează datele documentului.

Fără parametri.
Returnează: `List<int>`

### getViewState

> Metoda `getViewState` returnează vizualizarea curentă a camerei.

Fără parametri.
Returnează: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoda `setViewState` mută camera curentă fără a modifica documentul.

Parametrii:

- `viewState` (tip `Object`): `{ x, y, zoom, rotation }`. Toate câmpurile sunt obligatorii și trebuie să conțină numere finite. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoda `getThumbnail` returnează miniatura capturată a documentului fără a reda pânza.

Transmite `"png"` sau `{ format: "png" }` pentru a primi un PNG codificat în Base64. Transmite
`"svg"` sau `{ format: "svg" }` pentru a primi un SVG care conține imaginea PNG capturată.
Fișierul SVG conține imaginea raster, fără a o converti în grafică vectorială. Dacă documentul nu are
o miniatură capturată, răspunsul este `null`. Pentru a exporta vizualizarea curentă a pânzei,
folosește `render` sau `renderSVG`.

Returnează: `String | null`

### setData

> Metoda `setData` înlocuiește documentul sau creează unul gol dacă primește `null`.

Parametrii:

- `data` (tip `List<int> | { data: List<int>, viewState?: Object } | null`): octeții documentului, un obiect care conține octeții și, opțional, vizualizarea camerei sau `null` pentru resetare. Dacă starea vizualizării nu este validă, se returnează un mesaj `error` și se păstrează documentul curent.

### reset

> Metoda `reset` înlocuiește documentul curent cu unul gol.

Fără parametri.

### render

> Metoda `render` redă documentul ca imagine PNG.

Toți parametrii sunt opționali. Dacă omiți parametrii camerei și dimensiunile, Butterfly
exportă porțiunea vizibilă a pânzei. Pentru a exporta de la originea documentului,
setează `x: 0`, `y: 0`, `scale: 1` și `rotation: 0` împreună cu dimensiunile
dorite la export.

Marginile măresc dimensiunile imaginii exportate. Lățimea finală este `width + left + right`,
iar înălțimea finală este `height + top + bottom`.

Atât pentru `render`, cât și pentru `renderSVG`, transmite numere finite pentru setările camerei,
dimensiuni și margini. Lățimea, înălțimea și factorul de scară trebuie să fie mai mari decât zero.
Opțiunile nevalide sau eșecul redării declanșează un eveniment `error`. Câmpul `message.method`
identifică comanda, iar `message.message` descrie problema.

Parametrii:

| Parametru          | Tip       | Implicit                            | Descriere                                                                                                 |
| ------------------ | --------- | ----------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordonata x a vizualizării curente | Poziția pe axa x a vizualizării exportate în document.                                    |
| `y`                | `Number`  | Coordonata y a vizualizării curente | Poziția pe axa y a vizualizării exportate în document.                                    |
| `width`            | `Number`  | Lățimea zonei vizibile curente      | Lățimea imaginii exportate, în pixeli.                                                    |
| `height`           | `Number`  | Înălțimea zonei vizibile curente    | Înălțimea imaginii exportate, în pixeli.                                                  |
| `scale`            | `Number`  | Zoomul curent                       | Zoomul camerei folosit la export.                                                         |
| `rotation`         | `Number`  | Rotația curentă                     | Rotația camerei, în radiani.                                                              |
| `padding`          | `Object`  | `0` pe toate laturile               | Pixeli suplimentari adăugați la export prin câmpurile `top`, `right`, `bottom` și `left`. |
| `renderBackground` | `Boolean` | `true`                              | Stabilește dacă se include fundalul documentului.                                         |

Returnează `String` (imagine codificată în Base64)

### renderSVG

> Metoda `renderSVG` redă documentul ca imagine SVG.

Acceptă aceiași parametri opționali de vizualizare ca `render`. Dacă îi omiți, se exportă
porțiunea vizibilă a pânzei. Dacă setezi explicit camera la transformarea identitate, exportul
începe de la originea documentului.

Parametrii:

| Parametru          | Tip       | Implicit                            | Descriere                                                                                                 |
| ------------------ | --------- | ----------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordonata x a vizualizării curente | Poziția pe axa x a vizualizării exportate în document.                                    |
| `y`                | `Number`  | Coordonata y a vizualizării curente | Poziția pe axa y a vizualizării exportate în document.                                    |
| `width`            | `Number`  | Lățimea zonei vizibile curente      | Lățimea imaginii exportate, în pixeli.                                                    |
| `height`           | `Number`  | Înălțimea zonei vizibile curente    | Înălțimea imaginii exportate, în pixeli.                                                  |
| `scale`            | `Number`  | Zoomul curent                       | Zoomul camerei folosit la export.                                                         |
| `rotation`         | `Number`  | Rotația curentă                     | Rotația camerei, în radiani.                                                              |
| `padding`          | `Object`  | `0` pe toate laturile               | Pixeli suplimentari adăugați la export prin câmpurile `top`, `right`, `bottom` și `left`. |
| `renderBackground` | `Boolean` | `true`                              | Stabilește dacă se include fundalul documentului.                                         |

Returnează: `String` (SVG)
