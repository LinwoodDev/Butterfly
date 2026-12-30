---
title: Bädda in
---

Med inbäddning kan du enkelt lägga till appen på din webbplats.
Lägg till följande kod på webbplatsen:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Alternativ

| Alternativ | Typ                                                                                           | Standard | Beskrivning                                                                                                                                                 |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | Tillåt att dokumentet sparas. Om alternativet är avstängt visas bara en knapp för att avsluta                                               |
| editable   | Boolean (true, false)                                                      | true     | Tillåt redigering. Om alternativet är avstängt är dokumentet skrivskyddat                                                                   |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Ange hur helskärmsläget ska fungera. Inbäddningar växlar aldrig automatiskt till webbläsarens eller systemets helskärmsläge                 |
| language   | String (..., system, user) | user     | Dokumentets språk. Med värdet system hämtas språket från webbläsaren. Med värdet user används det språk användaren har valt |
| fileName   | String                                                                                        |          | Visa det här filnamnet i inbäddningens rubrik. Det påverkar bara visningen och ändrar inte dokumentets metadata                             |

### Helskärmslägen

| Värde         | Ursprunglig layout | Växla | Webbläsarens eller systemets helskärmsläge |
| ------------- | ------------------ | ----- | ------------------------------------------ |
| enabled       | Normal             | Ja    | När användaren aktiverar det               |
| layoutOnly    | Normal             | Ja    | Aldrig                                     |
| startInLayout | Helskärm           | Ja    | Aldrig                                     |
| forced        | Helskärm           | Nej   | Aldrig                                     |
| disabled      | Normal             | Nej   | Aldrig                                     |

## Meddelanden

Inbäddningen använder webbläsarens `postMessage`-händelser. Bara det direkt överordnade fönstret kan
skicka kommandon. Butterfly låser det överordnade fönstrets HTTP(S)-ursprung utifrån hänvisningsadressen eller,
om ingen HTTP(S)-hänvisning finns, det första identifierade kommandot från det överordnade fönstret.
Meddelanden från andra fönster eller ändrade ursprung ignoreras.

Om webbläsaren utelämnar hänvisningsadressen skickar du ett kommando som `getViewState`
när redigeraren har lästs in för att aktivera aviseringar. En filbaserad Joplin-panel
kan också ha ett ogenomskinligt ursprung som anges som `"null"`. Butterfly accepterar
det ursprunget bara om inget HTTP(S)-ursprung är låst. I så fall skickas svaren, inklusive dokumentdata,
till det direkt överordnade fönstret med målursprunget `*`
eftersom webbläsaren inte kan adressera ett ogenomskinligt ursprung med namn.

Skicka meddelanden till iframe-elementet med
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly skickar tillbaka meddelanden
till det överordnade fönstret i samma format:
`{ type: string, message?: unknown }`.

I [inbäddningsexemplet](/community/embed-example/) kan du prova en sida som skickar meddelanden
till iframe-elementet och lyssnar på meddelanden från det.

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

Läs in dokumentets byte i inbäddningen genom att skicka en array med bytevärden:

```javascript
sendToButterfly('setData', documentBytes);
```

Vyn är skild från dokumentets byte. För att spara och återställa samma
kameravy anropar du `getViewState` och sparar svaret tillsammans med dokumentets byte. Skicka båda till `setData`
när du läser in dokumentet:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Om du skickar båda i samma `setData`-meddelande används vyn när det nya
dokumentet har lästs in. Flytta vyn i den aktuella inbäddningen utan att ersätta dokumentet med hjälp av
`setViewState`.

För att ersätta det aktuella dokumentet med ett nytt tomt dokument utan att läsa in
iframe-elementet på nytt skickar du något av följande meddelanden:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Händelser

Lyssna på händelser med `window.addEventListener('message', ...)`.

### save

> Händelsen `save` skickas när användaren klickar på sparknappen.

Parametrar:

- `message` (typ `List<int>`): dokumentets data.

### exit

> Händelsen `exit` skickas när användaren klickar på knappen för att avsluta.

Parametrar:

- `message` (typ `List<int>`): dokumentets data.

### change

> Händelsen `change` skickas när användaren ändrar dokumentet.

Parametrar:

- `message` (typ `List<int>`): dokumentets data.

### viewChange

> Händelsen `viewChange` skickas när kamerans position, zoom eller rotation har ändrats. Medan vyn rör sig slås tätt följande händelser ihop.

Parametrar:

- `message` (typ `Object`): `{ x, y, zoom, rotation }` för den aktuella vyn.

## Metoder

Anropa metoder med `iframe.contentWindow.postMessage(...)`. Metoder som returnerar data
skickar tillbaka ett nytt meddelande med samma `type`.

### getData

> Metoden `getData` returnerar dokumentets data.

Inga parametrar.
Returnerar: `List<int>`

### getViewState

> Metoden `getViewState` returnerar den aktuella kameravyn.

Inga parametrar.
Returnerar: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoden `setViewState` flyttar den aktuella kameran utan att ändra dokumentet.

Parametrar:

- `viewState` (typ `Object`): `{ x, y, zoom, rotation }`. Alla fält är obligatoriska och måste innehålla ändliga tal. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoden `getThumbnail` returnerar dokumentets sparade miniatyrbild utan att rendera ritytan.

Skicka `"png"` eller `{ format: "png" }` för att få en Base64-kodad PNG-bild. Skicka
`"svg"` eller `{ format: "svg" }` för att få en SVG som innehåller den sparade PNG-bilden.
SVG-filen innehåller en rasterbild och saknar vektorgrafik. Om dokumentet saknar
en sparad miniatyrbild är svaret `null`. Använd `render` eller `renderSVG` för att
exportera den aktuella vyn av ritytan i stället.

Returnerar: `String | null`

### setData

> Metoden `setData` ersätter dokumentet eller skapar ett nytt tomt dokument om du skickar `null`.

Parametrar:

- `data` (typ `List<int> | { data: List<int>, viewState?: Object } | null`): dokumentets byte, ett objekt som innehåller dessa byte och en valfri kameravy eller `null` för att återställa dokumentet. Ogiltiga vytillstånd ger ett `error`-meddelande och lämnar det aktuella dokumentet oförändrat.

### reset

> Metoden `reset` ersätter det aktuella dokumentet med ett nytt tomt dokument.

Inga parametrar.

### render

> Metoden `render` renderar dokumentet som en PNG-bild.

Alla parametrar är valfria. Om du utelämnar kamera- och storleksparametrarna exporterar Butterfly
den del av ritytan som syns just nu. För att exportera från dokumentets origo
anger du `x: 0`, `y: 0`, `scale: 1` och `rotation: 0` tillsammans med önskad
utdatastorlek.

Utfyllnad ökar bildens mått. Slutbredden är `width + left + right`
och sluthöjden är `height + top + bottom`.

Ange ändliga tal för kamerainställningar, mått och utfyllnad
för både `render` och `renderSVG`. Bredd, höjd och skala måste vara större än noll.
Ogiltiga alternativ eller misslyckad rendering ger en `error`-händelse. Fältet `message.method` identifierar kommandot
och `message.message` beskriver problemet.

Parametrar:

| Parameter          | Typ       | Standard                | Beskrivning                                                                                 |
| ------------------ | --------- | ----------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuell vys x-koordinat | Den exporterade vyns x-position i dokumentet.                               |
| `y`                | `Number`  | Aktuell vys y-koordinat | Den exporterade vyns y-position i dokumentet.                               |
| `width`            | `Number`  | Den aktuella vyns bredd | Bildens bredd i pixlar.                                                     |
| `height`           | `Number`  | Den aktuella vyns höjd  | Bildens höjd i pixlar.                                                      |
| `scale`            | `Number`  | Aktuell zoom            | Kamerans zoom vid exporten.                                                 |
| `rotation`         | `Number`  | Aktuell rotation        | Kamerans rotation i radianer.                                               |
| `padding`          | `Object`  | Alla sidor `0`          | Extra pixlar som läggs till med fälten `top`, `right`, `bottom` och `left`. |
| `renderBackground` | `Boolean` | `true`                  | Om dokumentets bakgrund ska tas med.                                        |

Returvärde: `String` (Base64-kodad bild)

### renderSVG

> Metoden `renderSVG` renderar dokumentet som en SVG-bild.

Samma valfria vyparametrar som för `render` kan användas. Om du utelämnar dem exporteras den del av ritytan som syns just nu.
Om du uttryckligen anger en identitetstransformation för kameran börjar exporten
vid dokumentets origo.

Parametrar:

| Parameter          | Typ       | Standard                | Beskrivning                                                                                 |
| ------------------ | --------- | ----------------------- | ------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuell vys x-koordinat | Den exporterade vyns x-position i dokumentet.                               |
| `y`                | `Number`  | Aktuell vys y-koordinat | Den exporterade vyns y-position i dokumentet.                               |
| `width`            | `Number`  | Den aktuella vyns bredd | Bildens bredd i pixlar.                                                     |
| `height`           | `Number`  | Den aktuella vyns höjd  | Bildens höjd i pixlar.                                                      |
| `scale`            | `Number`  | Aktuell zoom            | Kamerans zoom vid exporten.                                                 |
| `rotation`         | `Number`  | Aktuell rotation        | Kamerans rotation i radianer.                                               |
| `padding`          | `Object`  | Alla sidor `0`          | Extra pixlar som läggs till med fälten `top`, `right`, `bottom` och `left`. |
| `renderBackground` | `Boolean` | `true`                  | Om dokumentets bakgrund ska tas med.                                        |

Returnerar: `String` (SVG)
