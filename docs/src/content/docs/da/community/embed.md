---
title: Indlejr
---

Med indlejring kan du nemt føje appen til dit websted.
Indsæt følgende kode på dit websted:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Indstillinger

| Valgmulighed | Type                                                                                          | Standard | Beskrivelse                                                                                                                                                         |
| ------------ | --------------------------------------------------------------------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save         | Boolean (true, false)                                                      | true     | Tillad lagring. Hvis det er slået fra, vises kun knappen til at afslutte.                                                           |
| editable     | Boolean (true, false)                                                      | true     | Tillad redigering. Når det er slået fra, kan dokumentet kun læses.                                                                  |
| fullScreen   | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Indstil, hvordan fuld skærm fungerer. Den indlejrede editor skifter aldrig automatisk til fuld skærm i browseren eller systemet.    |
| language     | String (..., system, user) | user     | Dokumentets sprog. Værdien system bruger browserens sprog. Værdien user bruger det sprog, som brugeren foretrækker. |
| fileName     | String                                                                                        |          | Vis filnavnet i den indlejrede editors titel. Det ændrer kun visningen og påvirker ikke dokumentets metadata.                       |

### Fuldskærmstilstande

| Værdi         | Startlayout | Skift | Fuld skærm i browser eller system |
| ------------- | ----------- | ----- | --------------------------------- |
| enabled       | Normal      | Ja    | Når brugeren slår det til         |
| layoutOnly    | Normal      | Ja    | Aldrig                            |
| startInLayout | Fuld skærm  | Ja    | Aldrig                            |
| forced        | Fuld skærm  | Nej   | Aldrig                            |
| disabled      | Normal      | Nej   | Aldrig                            |

## Beskeder

Den indlejrede editor bruger browserens `postMessage`-hændelser. Kun det direkte overordnede vindue kan sende kommandoer. Butterfly fastlåser det overordnede vindues HTTP(S)-oprindelse ud fra henvisningsadressen eller, hvis HTTP(S)-adressen mangler, den første genkendte kommando fra vinduet.
Beskeder fra andre vinduer eller ændrede oprindelser ignoreres.

Udelader browseren henvisningsadressen, så send en kommando som `getViewState` efter indlæsning af editoren for at aktivere meddelelser. Et filbaseret Joplin-panel kan også have en uigennemsigtig oprindelse angivet som `"null"`. Butterfly accepterer kun denne oprindelse, hvis ingen HTTP(S)-oprindelse er fastlåst. Svar, herunder dokumentdata, sendes da til det direkte overordnede vindue med `*` som mål, fordi browseren ikke kan angive en uigennemsigtig oprindelse ved navn.

Send beskeder til iframe med `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly sender beskeder tilbage til det overordnede vindue i samme format: `{ type: string, message?: unknown }`.

Se en fungerende side, der sender og modtager beskeder fra iframe, i [eksemplet på indlejring](/community/embed-example/).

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

Send et array af byteværdier for at indlæse dokumentet i den indlejrede editor:

```javascript
sendToButterfly('setData', documentBytes);
```

Visningen er adskilt fra dokumentets bytes. Kald `getViewState`, og gem svaret sammen med dokumentets bytes for at kunne gendanne samme kameravisning. Send begge dele til `setData`, når dokumentet indlæses:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Send begge dele i én `setData`-besked for at anvende visningen, når det nye dokument er indlæst. Brug `setViewState` til at flytte visningen uden at erstatte det indlejrede dokument.

Send en af disse beskeder for at erstatte dokumentet med et tomt dokument uden at genindlæse iframe:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Hændelser

Lyt efter hændelser med `window.addEventListener('message', ...)`.

### save

> Hændelsen `save` udløses, når brugeren klikker på knappen Gem.

Parametre:

- `message` (type `List<int>`): dokumentets data.

### exit

> Hændelsen `exit` udløses, når brugeren klikker på knappen Afslut.

Parametre:

- `message` (type `List<int>`): dokumentets data.

### change

> Hændelsen `change` udløses, når brugeren ændrer dokumentet.

Parametre:

- `message` (type `List<int>`): dokumentets data.

### viewChange

> Hændelsen `viewChange` udløses efter ændringer af kameraposition, zoom eller rotation. Under bevægelse samles hændelser og sendes efter en kort pause.

Parametre:

- `message` (type `Object`): `{ x, y, zoom, rotation }` for den aktuelle visning.

## Metoder

Kald metoder med `iframe.contentWindow.postMessage(...)`. Metoder, der returnerer data, sender en ny besked tilbage med samme `type`.

### getData

> Metoden `getData` returnerer dokumentets data.

Ingen parametre.
Returnerer: `List<int>`

### getViewState

> Metoden `getViewState` returnerer den aktuelle kameravisning.

Ingen parametre.
Returnerer: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoden `setViewState` flytter kameraet uden at ændre dokumentet.

Parametre:

- `viewState` (type `Object`): `{ x, y, zoom, rotation }`. Alle felter kræves og skal indeholde endelige tal. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoden `getThumbnail` returnerer dokumentets gemte miniaturebillede uden at gengive lærredet.

Angiv `"png"` eller `{ format: "png" }` for at få en Base64-kodet PNG. Angiv `"svg"` eller `{ format: "svg" }` for at få en SVG med det gemte PNG-billede.
SVG-filen omslutter et rasterbillede uden at konvertere det til vektorgrafik. Hvis dokumentet ikke har et gemt miniaturebillede, er svaret `null`. Brug `render` eller `renderSVG` til at eksportere den aktuelle visning af lærredet.

Returnerer: `String | null`

### setData

> Metoden `setData` erstatter dokumentet eller opretter et nyt, tomt dokument, hvis den modtager `null`.

Parametre:

- `data` (type `List<int> | { data: List<int>, viewState?: Object } | null`): dokumentets bytes, et objekt med bytes og en valgfri kameravisning eller `null` for at nulstille dokumentet. En ugyldig visning giver en `error`-besked og bevarer det aktuelle dokument.

### reset

> Metoden `reset` erstatter det aktuelle dokument med et nyt, tomt dokument.

Ingen parametre.

### render

> Metoden `render` gengiver dokumentet som et PNG-billede.

Alle parametre er valgfrie. Uden kamera- eller størrelsesparametre eksporterer Butterfly den synlige del af lærredet. Angiv `x: 0`, `y: 0`, `scale: 1` og `rotation: 0` sammen med den ønskede størrelse for at eksportere fra dokumentets udgangspunkt.

Indvendig margen øger størrelsen. Den endelige bredde er `width + left + right`, og højden er `height + top + bottom`.

Brug endelige tal til kameraindstillinger, mål og margener i både `render` og `renderSVG`. Bredde, højde og skala skal være større end nul.
Ugyldige valg eller mislykket gengivelse giver en `error`-hændelse. `message.method` identificerer kommandoen, og `message.message` beskriver problemet.

Parametre:

| Parameter          | Type      | Standard                           | Varebeskrivelse                                                                             |
| ------------------ | --------- | ---------------------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Visningens aktuelle x-koordinat    | Den eksporterede visnings x-position i dokumentet.                          |
| `y`                | `Number`  | Visningens aktuelle y-koordinat    | Den eksporterede visnings y-position i dokumentet.                          |
| `width`            | `Number`  | Den synlige flades aktuelle bredde | Bredden på resultatet i pixels.                                             |
| `height`           | `Number`  | Den synlige flades aktuelle højde  | Højden på resultatet i pixels.                                              |
| `scale`            | `Number`  | Aktuelt zoomniveau                 | Kameraets zoom ved eksport.                                                 |
| `rotation`         | `Number`  | Aktuel rotation                    | Kameraets rotation i radianer.                                              |
| `padding`          | `Object`  | `0` på alle sider                  | Ekstra pixels i resultatet fra felterne `top`, `right`, `bottom` og `left`. |
| `renderBackground` | `Boolean` | `true`                             | Om dokumentets baggrund skal medtages.                                      |

Returnerer: `String` (Base64-kodet billede)

### renderSVG

> Metoden `renderSVG` gengiver dokumentet som et SVG-billede.

Accepterer de samme valgfrie visningsparametre som `render`. Udelader du dem, eksporteres den synlige del af lærredet. Angiv en identitetstransformation for kameraet for at eksportere fra dokumentets udgangspunkt.

Parametre:

| Parameter          | Type      | Standard                           | Varebeskrivelse                                                                             |
| ------------------ | --------- | ---------------------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Visningens aktuelle x-koordinat    | Den eksporterede visnings x-position i dokumentet.                          |
| `y`                | `Number`  | Visningens aktuelle y-koordinat    | Den eksporterede visnings y-position i dokumentet.                          |
| `width`            | `Number`  | Den synlige flades aktuelle bredde | Bredden på resultatet i pixels.                                             |
| `height`           | `Number`  | Den synlige flades aktuelle højde  | Højden på resultatet i pixels.                                              |
| `scale`            | `Number`  | Aktuelt zoomniveau                 | Kameraets zoom ved eksport.                                                 |
| `rotation`         | `Number`  | Aktuel rotation                    | Kameraets rotation i radianer.                                              |
| `padding`          | `Object`  | `0` på alle sider                  | Ekstra pixels i resultatet fra felterne `top`, `right`, `bottom` og `left`. |
| `renderBackground` | `Boolean` | `true`                             | Om dokumentets baggrund skal medtages.                                      |

Returnerer: `String` (SVG)
