---
title: Innebygging
---

Med innebygging kan du enkelt ta i bruk appen på nettstedet ditt.
Legg inn følgende kode på nettstedet ditt:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Alternativer

| Alternativ | Type                                                                                          | Standard | Beskrivelse                                                                                                                                            |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| save       | Boolean (true, false)                                                      | true     | Tillat lagring. Ellers vises bare en knapp for å avslutte                                                                              |
| editable   | Boolean (true, false)                                                      | true     | Tillat redigering. Ellers er dokumentet skrivebeskyttet                                                                                |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Angi hvordan fullskjermmodus skal fungere. Den innebygde appen aktiverer aldri fullskjermmodus i nettleseren eller systemet automatisk |
| language   | String (..., system, user) | user     | Språket i dokumentet. Med system hentes språket fra nettleseren. Med user brukes språket brukeren har valgt            |
| fileName   | String                                                                                        |          | Vis dette filnavnet i tittelen på den innebygde appen. Dette påvirker bare visningen og endrer ikke dokumentets metadata               |

### Fullskjermmoduser

| Verdi         | Startoppsett | Slå av eller på | Fullskjermmodus i nettleser eller system |
| ------------- | ------------ | --------------- | ---------------------------------------- |
| enabled       | Vanlig       | Ja              | Når brukeren aktiverer det               |
| layoutOnly    | Vanlig       | Ja              | Aldri                                    |
| startInLayout | Full skjerm  | Ja              | Aldri                                    |
| forced        | Full skjerm  | Nei             | Aldri                                    |
| disabled      | Vanlig       | Nei             | Aldri                                    |

## Meldinger

Den innebygde appen bruker `postMessage`-hendelser i nettleseren. Bare det direkte overordnede vinduet kan
sende kommandoer. Butterfly låser det overordnede vinduets HTTP(S)-opprinnelse ut fra henvisningsadressen eller,
hvis en slik HTTP(S)-adresse mangler, den første gjenkjente kommandoen fra vinduet.
Meldinger fra andre vinduer eller endrede opprinnelser ignoreres.

Hvis nettleseren utelater henvisningsadressen, sender du en kommando som `getViewState`
når redigeringsverktøyet er lastet inn, for å aktivere varsler. Et filbasert Joplin-panel
kan også ha en ugjennomsiktig opprinnelse som oppgis som `"null"`. Butterfly godtar
denne opprinnelsen bare hvis ingen HTTP(S)-opprinnelse er låst. I så fall går svarene,
inkludert dokumentdata, til det direkte overordnede vinduet med målopprinnelsen `*`
fordi nettleseren ikke kan angi en ugjennomsiktig opprinnelse ved navn.

Send meldinger til iframe-elementet med
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly sender meldinger
tilbake til det overordnede vinduet i samme format:
`{ type: string, message?: unknown }`.

Se [eksemplet på innebygging](/community/embed-example/) for en fungerende side som sender
meldinger til iframe-elementet og lytter etter meldinger derfra.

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

Send en tabell med byteverdier for å laste inn dokumentets byte i den innebygde appen:

```javascript
sendToButterfly('setData', documentBytes);
```

Visningen lagres separat fra dokumentets byte. For å lagre og gjenopprette samme
kameravisning ber du om `getViewState` og lagrer svaret sammen med bytene. Send
begge til `setData` når du laster inn dokumentet:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Sender du begge i én `setData`-melding, tas visningen i bruk etter at det nye
dokumentet er lastet inn. For å flytte visningen i den innebygde appen uten å erstatte dokumentet bruker du
`setViewState` i stedet.

For å erstatte gjeldende dokument med et nytt, tomt dokument uten å laste inn
iframe-elementet på nytt, sender du en av disse meldingene:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Hendelser

Lytt etter hendelser med `window.addEventListener('message', ...)`.

### save

> Hendelsen `save` utløses når brukeren klikker på lagreknappen.

Parametre:

- `message` (type `List<int>`): Dokumentdataene.

### exit

> Hendelsen `exit` utløses når brukeren klikker på avsluttknappen.

Parametre:

- `message` (type `List<int>`): Dokumentdataene.

### change

> Hendelsen `change` utløses når brukeren endrer dokumentet.

Parametre:

- `message` (type `List<int>`): Dokumentdataene.

### viewChange

> Hendelsen `viewChange` utløses etter at kameraet har endret posisjon, zoomnivå eller rotasjon. Mens visningen beveger seg, slås raske endringer sammen til én hendelse.

Parametre:

- `message` (type `Object`): `{ x, y, zoom, rotation }` for gjeldende visning.

## Metoder

Kall metoder med `iframe.contentWindow.postMessage(...)`. Metoder som returnerer
data, sender en ny melding tilbake med samme `type`.

### getData

> Metoden `getData` returnerer dokumentdataene.

Ingen parametere.
Returnerer: `List<int>`

### getViewState

> Metoden `getViewState` returnerer gjeldende kameravisning.

Ingen parametere.
Returnerer: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoden `setViewState` flytter kameraet uten å endre dokumentet.

Parametre:

- `viewState` (type `Object`): `{ x, y, zoom, rotation }`. Alle feltene er obligatoriske og må inneholde endelige tall. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoden `getThumbnail` returnerer det lagrede miniatyrbildet av dokumentet uten å gjengi lerretet.

Send inn `"png"` eller `{ format: "png" }` for å få et Base64-kodet PNG-bilde. Send inn
`"svg"` eller `{ format: "svg" }` for å få en SVG som inneholder det lagrede PNG-bildet.
SVG-filen omslutter et rasterbilde og inneholder ingen vektorgrafikk. Hvis dokumentet
mangler et lagret miniatyrbilde, er svaret `null`. Bruk `render` eller `renderSVG` for å
eksportere gjeldende lerretsvisning i stedet.

Returnerer: `String | null`

### setData

> Metoden `setData` erstatter dokumentet eller oppretter et nytt, tomt dokument hvis du sender inn `null`.

Parametre:

- `data` (type `List<int> | { data: List<int>, viewState?: Object } | null`): Dokumentets byte, et objekt med bytene og eventuelt en kameravisning eller `null` for å tilbakestille dokumentet. En ugyldig visningstilstand gir en `error`-melding og lar gjeldende dokument være uendret.

### reset

> Metoden `reset` erstatter gjeldende dokument med et nytt, tomt dokument.

Ingen parametere.

### render

> Metoden `render` gjengir dokumentet som et PNG-bilde.

Alle parametere er valgfrie. Uten parametere for kamera eller størrelse eksporterer Butterfly
den synlige delen av lerretet. For å eksportere fra dokumentets origo angir du
`x: 0`, `y: 0`, `scale: 1` og `rotation: 0` sammen med ønsket
størrelse på resultatet.

Margene øker størrelsen på resultatet. Den endelige bredden er `width + left + right`
og den endelige høyden er `height + top + bottom`.

Bruk endelige tall for kamerainnstillinger,
dimensjoner og marger i både `render` og `renderSVG`. Bredde, høyde og skalafaktor må være større enn null.
Ugyldige valg eller mislykket gjengivelse utløser en `error`-hendelse. Feltet `message.method`
angir kommandoen, og `message.message` beskriver problemet.

Parametre:

| Parameter          | Type      | Standard                            | Beskrivelse                                                                               |
| ------------------ | --------- | ----------------------------------- | ----------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Gjeldende x-koordinat               | Den eksporterte visningens x-posisjon i dokumentet.                       |
| `y`                | `Number`  | Gjeldende y-koordinat               | Den eksporterte visningens y-posisjon i dokumentet.                       |
| `width`            | `Number`  | Gjeldende bredde på visningsområdet | Bredden på resultatet i piksler.                                          |
| `height`           | `Number`  | Gjeldende høyde på visningsområdet  | Høyden på resultatet i piksler.                                           |
| `scale`            | `Number`  | Gjeldende zoom                      | Kameraets zoomnivå ved eksport.                                           |
| `rotation`         | `Number`  | Gjeldende rotasjon                  | Kamerarotasjon i radianer.                                                |
| `padding`          | `Object`  | Alle sider `0`                      | Ekstra piksler legges til med feltene `top`, `right`, `bottom` og `left`. |
| `renderBackground` | `Boolean` | `true`                              | Om dokumentbakgrunnen skal tas med.                                       |

Returverdi: `String` (Base64-kodet bilde)

### renderSVG

> Metoden `renderSVG` gjengir dokumentet som et SVG-bilde.

Den godtar de samme valgfrie visningsparameterne som `render`. Utelater du dem, eksporteres
den synlige delen av lerretet. Angir du identitetstransformasjonen for kameraet, eksporteres visningen
fra dokumentets origo.

Parametre:

| Parameter          | Type      | Standard                            | Beskrivelse                                                                               |
| ------------------ | --------- | ----------------------------------- | ----------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Gjeldende x-koordinat               | Den eksporterte visningens x-posisjon i dokumentet.                       |
| `y`                | `Number`  | Gjeldende y-koordinat               | Den eksporterte visningens y-posisjon i dokumentet.                       |
| `width`            | `Number`  | Gjeldende bredde på visningsområdet | Bredden på resultatet i piksler.                                          |
| `height`           | `Number`  | Gjeldende høyde på visningsområdet  | Høyden på resultatet i piksler.                                           |
| `scale`            | `Number`  | Gjeldende zoom                      | Kameraets zoomnivå ved eksport.                                           |
| `rotation`         | `Number`  | Gjeldende rotasjon                  | Kamerarotasjon i radianer.                                                |
| `padding`          | `Object`  | Alle sider `0`                      | Ekstra piksler legges til med feltene `top`, `right`, `bottom` og `left`. |
| `renderBackground` | `Boolean` | `true`                              | Om dokumentbakgrunnen skal tas med.                                       |

Returnerer: `String` (SVG)
