---
title: Incrustació
---

La incrustació et permet integrar fàcilment l’aplicació al teu lloc web.
Afegeix aquest codi al teu lloc web:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opcions

| Opció      | Tipus                                                                                         | Per defecte | Descripció                                                                                                                                                                        |
| ---------- | --------------------------------------------------------------------------------------------- | ----------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true        | Permet desar. Si es desactiva, només es mostra el botó de sortida                                                                                                 |
| editable   | Boolean (true, false)                                                      | true        | Permet editar. Si es desactiva, el document serà només de lectura                                                                                                 |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled     | Configura el comportament del mode de pantalla completa. L’aplicació incrustada mai no activa automàticament la pantalla completa del navegador ni del sistema    |
| language   | String (..., system, user) | user        | Llengua del document. Amb el valor system, es detecta la llengua del navegador. Amb el valor user, es fa servir la llengua que prefereix l’usuari |
| fileName   | String                                                                                        |             | Mostra aquest nom de fitxer al títol de l’aplicació incrustada. Només afecta la visualització i no modifica les metadades del document                            |

### Modes de pantalla completa

| Valor         | Disposició inicial | Commuta | Pantalla completa del navegador o del sistema |
| ------------- | ------------------ | ------- | --------------------------------------------- |
| enabled       | Normal             | Sí      | Quan l’usuari l’activa                        |
| layoutOnly    | Normal             | Sí      | Mai                                           |
| startInLayout | Pantalla completa  | Sí      | Mai                                           |
| forced        | Pantalla completa  | No      | Mai                                           |
| disabled      | Normal             | No      | Mai                                           |

## Missatgeria

La incrustació fa servir els esdeveniments `postMessage` del navegador. Només la finestra mare directa pot
enviar ordres. Butterfly fixa l’origen HTTP(S) de la finestra mare a partir de l’URL de referència o,
si no hi ha cap referència HTTP(S), de la primera ordre reconeguda de la finestra mare.
S’ignoren els missatges d’altres finestres o d’orígens que hagin canviat.

Si el navegador omet la referència, envia una ordre com ara `getViewState`
quan es carregui l’editor per activar les notificacions. Un tauler del Joplin basat en fitxers
també pot tenir un origen opac, identificat com a `"null"`. Butterfly només accepta
aquest origen si no s’ha fixat cap origen HTTP(S). En aquest cas, les respostes,
incloses les dades del document, s’envien a la finestra mare directa amb l’origen de destinació `*`
perquè el navegador no pot identificar un origen opac pel nom.

Envia missatges a l’iframe amb
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly respon a la finestra mare
amb missatges de la mateixa estructura:
`{ type: string, message?: unknown }`.

A l’[exemple d’incrustació](/community/embed-example/) pots veure una pàgina en funcionament que envia
missatges a l’iframe i escolta els que en rep.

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

Per carregar els bytes d’un document a l’aplicació incrustada, envia una matriu de valors de byte:

```javascript
sendToButterfly('setData', documentBytes);
```

La vista és independent dels bytes del document. Per desar i recuperar la mateixa
vista de càmera, crida `getViewState` i desa la resposta juntament amb els bytes. Passa
tots dos valors a `setData` quan carreguis el document:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Si els envies en un sol missatge `setData`, la vista s’aplica un cop carregat
el document nou. Per desplaçar la vista actual sense substituir-ne el document,
fes servir `setViewState`.

Per substituir el document actual per un de nou en blanc sense tornar a carregar
l’iframe, envia un d’aquests dos missatges:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Esdeveniments

Escolta els esdeveniments amb `window.addEventListener('message', ...)`.

### save

> L’esdeveniment `save` s’emet quan l’usuari prem el botó de desar.

Paràmetres:

- `message` (tipus `List<int>`): les dades del document.

### exit

> L’esdeveniment `exit` s’emet quan l’usuari prem el botó de sortir.

Paràmetres:

- `message` (tipus `List<int>`): les dades del document.

### change

> L’esdeveniment `change` s’emet quan l’usuari modifica el document.

Paràmetres:

- `message` (tipus `List<int>`): les dades del document.

### viewChange

> L’esdeveniment `viewChange` s’emet quan canvia la posició, el zoom o la rotació de la càmera. Mentre la vista es mou, s’agrupen els esdeveniments successius.

Paràmetres:

- `message` (tipus `Object`): `{ x, y, zoom, rotation }` per a la vista actual.

## Mètodes

Crida els mètodes amb `iframe.contentWindow.postMessage(...)`. Els mètodes que retornen dades
responen amb un altre missatge amb el mateix `type`.

### getData

> El mètode `getData` retorna les dades del document.

Sense paràmetres.
Retorna: `List<int>`

### getViewState

> El mètode `getViewState` retorna la vista actual de la càmera.

Sense paràmetres.
Retorna: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> El mètode `setViewState` mou la càmera actual sense modificar el document.

Paràmetres:

- `viewState` (tipus `Object`): `{ x, y, zoom, rotation }`. Tots els camps són obligatoris i han de ser nombres finits. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> El mètode `getThumbnail` retorna la miniatura capturada del document sense renderitzar el llenç.

Passa `"png"` o `{ format: "png" }` per rebre un PNG codificat en Base64. Passa
`"svg"` o `{ format: "svg" }` per rebre un SVG que contingui el PNG capturat.
L’SVG conté una imatge de mapa de bits i no una representació vectorial. Si el document no té
cap miniatura capturada, la resposta és `null`. Per exportar la vista actual del llenç,
fes servir `render` o `renderSVG`.

Retorna: `String | null`

### setData

> El mètode `setData` substitueix el document o en crea un de nou en blanc si li passes `null`.

Paràmetres:

- `data` (tipus `List<int> | { data: List<int>, viewState?: Object } | null`): els bytes del document, un objecte amb els bytes i una vista de càmera opcional o `null` per reinicialitzar el document. Si l’estat de la vista no és vàlid, es retorna un missatge `error` i es conserva el document actual.

### reset

> El mètode `reset` substitueix el document actual per un de nou en blanc.

Sense paràmetres.

### render

> El mètode `render` genera una imatge PNG del document.

Tots els paràmetres són opcionals. Si no indiques cap paràmetre de càmera ni de mida, Butterfly
exporta la part del llenç que es veu en aquell moment. Per exportar des de l’origen del document,
indica `x: 0`, `y: 0`, `scale: 1` i `rotation: 0` juntament amb la mida
de sortida que vulguis.

El marge interior amplia les dimensions de sortida: l’amplada final és `width + left + right`
i l’alçada final és `height + top + bottom`.

Tant per a `render` com per a `renderSVG`, indica nombres finits per als paràmetres de càmera,
les dimensions i els marges interiors. L’amplada, l’alçada i l’escala han de ser superiors a zero.
Si les opcions no són vàlides o falla la renderització, es retorna un esdeveniment `error`. El camp `message.method`
identifica l’ordre i `message.message` descriu el problema.

Paràmetres:

| Paràmetre          | Tipus     | Per defecte                           | Descripció                                                                                                       |
| ------------------ | --------- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x de la vista actual       | Posició x de la vista exportada dins del document.                                               |
| `y`                | `Number`  | Coordenada y de la vista actual       | Posició y de la vista exportada dins del document.                                               |
| `width`            | `Number`  | Amplada actual de la finestra gràfica | Amplada de sortida en píxels.                                                                    |
| `height`           | `Number`  | Alçada actual de la finestra gràfica  | Alçada de sortida en píxels.                                                                     |
| `scale`            | `Number`  | Zoom actual                           | Zoom de la càmera que s’aplica en exportar.                                                      |
| `rotation`         | `Number`  | Rotació actual                        | Rotació de la càmera en radians.                                                                 |
| `padding`          | `Object`  | `0` a tots els costats                | Píxels addicionals que s’afegeixen a la sortida amb els camps `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                                | Indica si cal incloure el fons del document.                                                     |

Retorna un valor `String` (imatge codificada en Base64)

### renderSVG

> El mètode `renderSVG` genera una imatge SVG del document.

Admet els mateixos paràmetres de vista opcionals que `render`. Si els omets, s’exporta la part visible del llenç.
Si fixes explícitament la transformació de la càmera en la identitat, s’exporta
des de l’origen del document.

Paràmetres:

| Paràmetre          | Tipus     | Per defecte                           | Descripció                                                                                                       |
| ------------------ | --------- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x de la vista actual       | Posició x de la vista exportada dins del document.                                               |
| `y`                | `Number`  | Coordenada y de la vista actual       | Posició y de la vista exportada dins del document.                                               |
| `width`            | `Number`  | Amplada actual de la finestra gràfica | Amplada de sortida en píxels.                                                                    |
| `height`           | `Number`  | Alçada actual de la finestra gràfica  | Alçada de sortida en píxels.                                                                     |
| `scale`            | `Number`  | Zoom actual                           | Zoom de la càmera que s’aplica en exportar.                                                      |
| `rotation`         | `Number`  | Rotació actual                        | Rotació de la càmera en radians.                                                                 |
| `padding`          | `Object`  | `0` a tots els costats                | Píxels addicionals que s’afegeixen a la sortida amb els camps `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                                | Indica si cal incloure el fons del document.                                                     |

Retorna: `String` (SVG)
