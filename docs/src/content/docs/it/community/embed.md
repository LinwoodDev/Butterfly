---
title: Incorpora in pagina web
---

L'incorporazione è un modo semplice per includere l'applicazione nel tuo sito web.
Aggiungi il seguente codice al tuo sito web:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opzioni

| Opzione    | Tipo                                                                                          | Predefinito | Descrizione                                                                                                                                                                               |
| ---------- | --------------------------------------------------------------------------------------------- | ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Booleano (true, false)                                                     | true        | Abilita il salvataggio. Se disabilitato, verrà mostrato solo un pulsante di uscita                                                                                        |
| editable   | Booleano (true, false)                                                     | true        | Abilita le modifiche. Se disabilitato, il documento sarà in sola lettura                                                                                                  |
| fullScreen | Stringa (enabled, layoutOnly, startInLayout, forced, disabled)             | enabled     | Configura il comportamento della modalità a schermo intero. L’app incorporata non attiva mai automaticamente lo schermo intero del browser o del sistema. |
| language   | String (..., system, user) | user        | Lingua del documento. Se il sistema, la lingua verrà rilevata dal browser. Se l'utente, la lingua imposterà la preferenza dell'utente                     |
| fileName   | Stringa                                                                                       |             | Mostra questo nome file nel titolo dell’app incorporata. Cambia solo la visualizzazione. I metadati del documento restano invariati.      |

### Modalità a schermo intero

| Valore        | Disposizione iniziale | Interruttore | Schermo intero del browser o del sistema |
| ------------- | --------------------- | ------------ | ---------------------------------------- |
| enabled       | Normale               | Sì           | Quando attivato dall’utente              |
| layoutOnly    | Normale               | Sì           | Mai                                      |
| startInLayout | Schermo intero        | Sì           | Mai                                      |
| forced        | Schermo intero        | No           | Mai                                      |
| disabled      | Normale               | No           | Mai                                      |

## Scambio di messaggi

L’app incorporata usa gli eventi `postMessage` del browser. Solo la finestra padre diretta può inviare comandi. Butterfly fissa l’origine HTTP(S) della finestra padre in base al referrer oppure, se manca un referrer HTTP(S), al primo comando riconosciuto della finestra padre.
I messaggi provenienti da altre finestre o la cui origine è cambiata vengono ignorati.

Se il browser omette il referrer, invia un comando come `getViewState` dopo il caricamento dell’editor per attivare le notifiche. Anche un pannello di Joplin caricato da un file può avere un’origine opaca, indicata come `"null"`. Butterfly accetta tale origine solo se non è stata fissata alcuna origine HTTP(S). In questo caso, le risposte, compresi i dati del documento, vengono inviate alla finestra padre diretta con origine di destinazione `*` perché il browser non può indicare un’origine opaca per nome.

Invia messaggi all’iframe con `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly risponde alla finestra padre con messaggi dello stesso formato:
`{ type: string, message?: unknown }`.

L’[esempio di incorporamento](/community/embed-example/) mostra una pagina che invia messaggi all’iframe e riceve le sue risposte.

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

Per caricare i byte del documento nell’app incorporata, invia un array di byte.

```javascript
sendToButterfly('setData', documentBytes);
```

La vista è separata dai byte del documento. Per salvare e ripristinare la stessa vista della fotocamera, chiama `getViewState` e salva la risposta insieme ai byte. Al caricamento del documento, passa entrambi a `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Se invii entrambi in un unico messaggio `setData`, la vista viene applicata dopo il caricamento del nuovo documento. Per spostare la vista incorporata corrente senza sostituire il documento, usa `setViewState`.

Per sostituire il documento corrente con uno vuoto senza ricaricare l’iframe, invia uno dei messaggi seguenti.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Eventi

Resta in ascolto degli eventi con `window.addEventListener('message', ...)`.

### save

> L’evento `save` viene emesso quando si fa clic sul pulsante di salvataggio.

Parametri:

- `message` (tipo `List<int>`) contiene i dati del documento.

### exit

> L’evento `exit` viene emesso quando si fa clic sul pulsante di uscita.

Parametri:

- `message` (tipo `List<int>`) contiene i dati del documento.

### change

> L’evento `change` viene emesso quando si modifica il documento.

Parametri:

- `message` (tipo `List<int>`) contiene i dati del documento.

### viewChange

> L’evento `viewChange` viene emesso quando cambia la posizione della fotocamera, lo zoom o la rotazione. Durante lo spostamento della vista, gli eventi vengono raggruppati ed emessi dopo una breve pausa.

Parametri:

- `message` (tipo `Object`): `{ x, y, zoom, rotation }` per la vista corrente.

## Metodi

Richiama i metodi con `iframe.contentWindow.postMessage(...)`. I metodi che restituiscono dati inviano un altro messaggio con lo stesso `type`.

### getData

> Il metodo `getData` restituisce i dati del documento.

Nessun parametro.
Restituisce: `List<int>`

### getViewState

> Il metodo `getViewState` restituisce la vista corrente della fotocamera.

Nessun parametro.
Restituisce: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Il metodo `setViewState` sposta la fotocamera senza modificare il documento.

Parametri:

- `viewState` (tipo `Object`): `{ x, y, zoom, rotation }`. Tutti i campi sono obbligatori e devono contenere numeri finiti. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Il metodo `getThumbnail` restituisce la miniatura acquisita del documento senza eseguire il rendering della tela.

Passa `"png"` o `{ format: "png" }` per ottenere un PNG codificato in Base64. Passa `"svg"` o `{ format: "svg" }` per ottenere un SVG contenente il PNG acquisito.
L’SVG racchiude un’immagine raster senza convertirla in grafica vettoriale. Se non è stata acquisita alcuna miniatura del documento, la risposta è `null`. Per esportare la vista corrente della tela, usa `render` o `renderSVG`.

Restituisce: `String | null`

### setData

> Il metodo `setData` sostituisce il documento o ne crea uno vuoto se riceve `null`.

Parametri:

- `data` (tipo `List<int> | { data: List<int>, viewState?: Object } | null`): i byte del documento, un oggetto contenente i byte e una vista facoltativa della fotocamera oppure `null` per reimpostare il documento. Se lo stato della vista non è valido, viene restituito un messaggio `error` e il documento corrente rimane invariato.

### reset

> Il metodo `reset` sostituisce il documento corrente con uno nuovo vuoto.

Nessun parametro.

### render

> Il metodo `render` genera un’immagine PNG del documento.

Tutti i parametri sono facoltativi. Senza parametri di fotocamera o dimensione, Butterfly esporta la parte visibile della tela. Per esportare dall’origine del documento, specifica `x: 0`, `y: 0`, `scale: 1` e `rotation: 0` insieme alle dimensioni di uscita desiderate.

I margini interni aumentano le dimensioni di uscita. La larghezza finale è `width + left + right` e l’altezza finale è `height + top + bottom`.

Sia per `render` sia per `renderSVG`, usa numeri finiti per le impostazioni della fotocamera, le dimensioni e la spaziatura interna. Larghezza, altezza e scala devono essere maggiori di zero.
Se le opzioni non sono valide o il rendering non riesce, viene restituito un evento `error`. Il campo `message.method` identifica il comando e `message.message` descrive il problema.

Parametri:

| Parametro          | Tipo      | Predefinito                       | Descrizione                                                                                         |
| ------------------ | --------- | --------------------------------- | --------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordinata x della vista corrente | Posizione orizzontale della vista esportata nel documento.                          |
| `y`                | `Number`  | Coordinata y della vista corrente | Posizione verticale della vista esportata nel documento.                            |
| `width`            | `Number`  | Larghezza dell’area visibile      | Larghezza di uscita in pixel.                                                       |
| `height`           | `Number`  | Altezza dell’area visibile        | Altezza di uscita in pixel.                                                         |
| `scale`            | `Number`  | Zoom corrente                     | Zoom della fotocamera usato per l’esportazione.                                     |
| `rotation`         | `Number`  | Rotazione corrente                | Rotazione della fotocamera in radianti.                                             |
| `padding`          | `Object`  | `0` su tutti i lati               | Pixel aggiuntivi in uscita specificati dai campi `top`, `right`, `bottom` e `left`. |
| `renderBackground` | `Boolean` | `true`                            | Indica se includere lo sfondo del documento.                                        |

Restituisce un valore di tipo `String` (immagine codificata in Base64)

### renderSVG

> Il metodo `renderSVG` genera un’immagine SVG del documento.

Accetta gli stessi parametri facoltativi della vista di `render`. Se li ometti viene esportata la parte visibile della tela. Impostando esplicitamente la trasformazione identità della fotocamera, l’esportazione parte dall’origine del documento.

Parametri:

| Parametro          | Tipo      | Predefinito                       | Descrizione                                                                                         |
| ------------------ | --------- | --------------------------------- | --------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordinata x della vista corrente | Posizione orizzontale della vista esportata nel documento.                          |
| `y`                | `Number`  | Coordinata y della vista corrente | Posizione verticale della vista esportata nel documento.                            |
| `width`            | `Number`  | Larghezza dell’area visibile      | Larghezza di uscita in pixel.                                                       |
| `height`           | `Number`  | Altezza dell’area visibile        | Altezza di uscita in pixel.                                                         |
| `scale`            | `Number`  | Zoom corrente                     | Zoom della fotocamera usato per l’esportazione.                                     |
| `rotation`         | `Number`  | Rotazione corrente                | Rotazione della fotocamera in radianti.                                             |
| `padding`          | `Object`  | `0` su tutti i lati               | Pixel aggiuntivi in uscita specificati dai campi `top`, `right`, `bottom` e `left`. |
| `renderBackground` | `Boolean` | `true`                            | Indica se includere lo sfondo del documento.                                        |

Restituisce: `String` (SVG)
