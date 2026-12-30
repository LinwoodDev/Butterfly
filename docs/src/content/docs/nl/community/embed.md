---
title: Insluiten
---

Insluiten is een eenvoudige manier om de app toe te voegen aan uw website.
Voeg de volgende code toe aan je website:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Instellingen

| Optie      | Type                                                                                          | Standaard | Beschrijving                                                                                                                                                                                    |
| ---------- | --------------------------------------------------------------------------------------------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Booleaanse waarde (true, false)                                            | true      | Schakel opslaan in. Indien uitgeschakeld wordt alleen een afsluitknop weergegeven                                                                                               |
| editable   | Booleaanse waarde (true, false)                                            | true      | Bewerken inschakelen. Indien uitgeschakeld zal het document alleen-lezen zijn                                                                                                   |
| fullScreen | Tekenreeks (enabled, layoutOnly, startInLayout, forced, disabled)          | enabled   | Stel het gedrag van de schermvullende modus in. Ingesloten editors schakelen nooit automatisch over naar volledig scherm in de browser of het systeem.          |
| language   | String (..., system, user) | user      | Taal van het document. Indien systeem wordt de taal van de browser gedetecteerd. Als gebruiker wordt de taal ingesteld op de voorkeur van de gebruiker          |
| fileName   | Tekenreeks                                                                                    |           | Toon deze bestandsnaam in de titel van de ingesloten editor. Dit verandert alleen de weergave. De metagegevens van het document blijven gelijk. |

### Modi voor volledig scherm

| Waarde        | Beginindeling   | Schakelaar | Volledig scherm van browser of systeem |
| ------------- | --------------- | ---------- | -------------------------------------- |
| enabled       | normaal         | Ja         | Als de gebruiker dit inschakelt        |
| layoutOnly    | normaal         | Ja         | Nooit                                  |
| startInLayout | Volledig scherm | Ja         | Nooit                                  |
| forced        | Volledig scherm | Nee        | Nooit                                  |
| disabled      | normaal         | Nee        | Nooit                                  |

## Berichtenverkeer

De ingesloten editor gebruikt `postMessage`-gebeurtenissen van de browser. Alleen het directe bovenliggende venster kan opdrachten sturen. Butterfly legt de HTTP(S)-oorsprong van het bovenliggende venster vast via de verwijzer of, bij gebrek aan een HTTP(S)-verwijzer, via de eerste herkende opdracht van dat venster.
Berichten van andere vensters of met een gewijzigde oorsprong worden genegeerd.

Geeft de browser geen verwijzer door, stuur dan na het laden van de editor een opdracht zoals `getViewState` om meldingen in te schakelen. Een uit een bestand geladen Joplin-paneel kan ook een ondoorzichtige oorsprong hebben, aangeduid met `"null"`. Butterfly accepteert die oorsprong alleen als er geen HTTP(S)-oorsprong is vastgelegd. Antwoorden, inclusief documentgegevens, gaan dan naar het directe bovenliggende venster met `*` als doeloorsprong. De browser kan een ondoorzichtige oorsprong niet op naam bereiken.

Stuur berichten naar het iframe met `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly stuurt berichten in dezelfde vorm terug naar het bovenliggende venster: `{ type: string, message?: unknown }`.

Bekijk het [insluitvoorbeeld](/community/embed-example/) voor een werkende pagina die berichten naar het iframe stuurt en ontvangt.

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

Stuur een array met bytewaarden om de documentbytes in de ingesloten editor te laden:

```javascript
sendToButterfly('setData', documentBytes);
```

De weergave staat los van de documentbytes. Roep `getViewState` aan en bewaar het antwoord samen met de bytes om dezelfde cameraweergave te kunnen herstellen. Geef bij het laden beide door aan `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Stuur beide in één `setData`-bericht om de weergave toe te passen nadat het nieuwe document is geladen. Gebruik `setViewState` om de ingesloten weergave te verplaatsen zonder het document te vervangen.

Stuur een van deze berichten om het huidige document door een leeg document te vervangen zonder het iframe te herladen:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Evenementen

Luister naar gebeurtenissen met `window.addEventListener('message', ...)`.

### save

> De gebeurtenis `save` treedt op wanneer de gebruiker op de opslagknop klikt.

Parameters:

- `message` (type `List<int>`): de documentgegevens.

### exit

> De gebeurtenis `exit` treedt op wanneer de gebruiker op de afsluitknop klikt.

Parameters:

- `message` (type `List<int>`): de documentgegevens.

### change

> De gebeurtenis `change` treedt op wanneer de gebruiker het document wijzigt.

Parameters:

- `message` (type `List<int>`): de documentgegevens.

### viewChange

> De gebeurtenis `viewChange` treedt op na een wijziging in camerapositie, zoomniveau of draaihoek. Tijdens het bewegen worden gebeurtenissen gebundeld en na een korte pauze verzonden.

Parameters:

- `message` (type `Object`): `{ x, y, zoom, rotation }` voor de huidige weergave.

## Methoden

Roep methoden aan met `iframe.contentWindow.postMessage(...)`. Methoden die gegevens teruggeven, sturen een nieuw bericht met dezelfde `type`.

### getData

> De methode `getData` geeft de documentgegevens terug.

Geen parameters.
Retourneert: `List<int>`

### getViewState

> De methode `getViewState` geeft de huidige cameraweergave terug.

Geen parameters.
Retourneert: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> De methode `setViewState` verplaatst de camera zonder het document te wijzigen.

Parameters:

- `viewState` (type `Object`): `{ x, y, zoom, rotation }`. Alle velden zijn verplicht en moeten eindige getallen bevatten. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> De methode `getThumbnail` geeft de vastgelegde documentminiatuur terug zonder het canvas te renderen.

Geef `"png"` of `{ format: "png" }` mee voor een PNG in Base64. Geef `"svg"` of `{ format: "svg" }` mee voor een SVG met de vastgelegde PNG.
De SVG bevat een rasterafbeelding zonder omzetting naar vectoren. Zonder vastgelegde miniatuur is het antwoord `null`. Gebruik `render` of `renderSVG` om de huidige canvasweergave te exporteren.

Retourneert: `String | null`

### setData

> De methode `setData` vervangt het document of maakt bij `null` een nieuw leeg document.

Parameters:

- `data` (type `List<int> | { data: List<int>, viewState?: Object } | null`): de documentbytes, een object met de bytes en een optionele cameraweergave of `null` om het document te herstellen naar de beginstaat. Een ongeldige weergavestatus levert een `error`-bericht op en behoudt het huidige document.

### reset

> De methode `reset` vervangt het huidige document door een nieuw leeg document.

Geen parameters.

### render

> De methode `render` zet het document om in een PNG-afbeelding.

Alle parameters zijn optioneel. Zonder camera- of grootteparameters exporteert Butterfly het zichtbare deel van het canvas. Gebruik `x: 0`, `y: 0`, `scale: 1` en `rotation: 0` met de gewenste uitvoergrootte om vanaf de oorsprong te exporteren.

Extra marges vergroten de uitvoer. De uiteindelijke breedte is `width + left + right` en de hoogte `height + top + bottom`.

Gebruik bij `render` en `renderSVG` eindige getallen voor camera-instellingen, afmetingen en marges. Breedte, hoogte en schaal moeten groter zijn dan nul.
Ongeldige opties of een mislukte weergave leveren een `error`-gebeurtenis op. `message.method` geeft de opdracht aan en `message.message` beschrijft het probleem.

Parameters:

| Parameter          | Type      | Standaard                              | Beschrijving                                                                          |
| ------------------ | --------- | -------------------------------------- | ------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Huidige x-coördinaat                   | X-positie van de geëxporteerde weergave in het document.              |
| `y`                | `Number`  | Huidige y-coördinaat                   | Y-positie van de geëxporteerde weergave in het document.              |
| `width`            | `Number`  | Huidige breedte van het weergavegebied | Uitvoerbreedte in pixels.                                             |
| `height`           | `Number`  | Huidige hoogte van het weergavegebied  | Uitvoerhoogte in pixels.                                              |
| `scale`            | `Number`  | Huidig zoomniveau                      | Zoomniveau van de camera voor de export.                              |
| `rotation`         | `Number`  | Huidige draaihoek                      | Draaihoek van de camera in radialen.                                  |
| `padding`          | `Object`  | Alle zijden `0`                        | Extra uitvoerpixels via de velden `top`, `right`, `bottom` en `left`. |
| `renderBackground` | `Boolean` | `true`                                 | Of de documentachtergrond wordt meegenomen.                           |

Resultaat: `String` (afbeelding in Base64)

### renderSVG

> De methode `renderSVG` zet het document om in een SVG-afbeelding.

Ondersteunt dezelfde optionele weergaveparameters als `render`. Laat ze weg om de huidige weergave te exporteren. Stel de camera expliciet in op de identiteitstransformatie om vanaf de oorsprong te exporteren.

Parameters:

| Parameter          | Type      | Standaard                              | Beschrijving                                                                          |
| ------------------ | --------- | -------------------------------------- | ------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Huidige x-coördinaat                   | X-positie van de geëxporteerde weergave in het document.              |
| `y`                | `Number`  | Huidige y-coördinaat                   | Y-positie van de geëxporteerde weergave in het document.              |
| `width`            | `Number`  | Huidige breedte van het weergavegebied | Uitvoerbreedte in pixels.                                             |
| `height`           | `Number`  | Huidige hoogte van het weergavegebied  | Uitvoerhoogte in pixels.                                              |
| `scale`            | `Number`  | Huidig zoomniveau                      | Zoomniveau van de camera voor de export.                              |
| `rotation`         | `Number`  | Huidige draaihoek                      | Draaihoek van de camera in radialen.                                  |
| `padding`          | `Object`  | Alle zijden `0`                        | Extra uitvoerpixels via de velden `top`, `right`, `bottom` en `left`. |
| `renderBackground` | `Boolean` | `true`                                 | Of de documentachtergrond wordt meegenomen.                           |

Retourneert: `String` (SVG)
