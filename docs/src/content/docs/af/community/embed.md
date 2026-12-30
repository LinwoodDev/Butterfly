---
title: Inbedding
---

Jy kan die toepassing maklik by jou webwerf insluit deur dit in te bed.
Voeg die volgende kode by jou webwerf:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opsies

| Opsie      | Tipe                                                                                          | Verstek | Beskrywing                                                                                                                                                                 |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | Laat toe dat die dokument gestoor word. As dit af is, verskyn slegs ’n knoppie om die toepassing te verlaat                                                |
| editable   | Boolean (true, false)                                                      | true    | Laat redigering toe. As dit af is, kan die dokument net gelees word                                                                                        |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | Stel die werking van volskermmodus op. Ingebedde toepassings skakel nooit outomaties oor na die blaaier of stelsel se volskermmodus nie                    |
| language   | String (..., system, user) | user    | Die dokument se taal. Met system word die taal uit die blaaier se instellings afgelei. Met user word die gebruiker se voorkeurtaal gebruik |
| fileName   | String                                                                                        |         | Wys hierdie lêernaam in die titel van die ingebedde toepassing. Dit verander net die vertoning en raak nie die dokument se metadata nie                    |

### Volskermmodusse

| Waarde        | Aanvanklike uitleg | Skakel aan of af | Volskermmodus van die blaaier of stelsel |
| ------------- | ------------------ | ---------------- | ---------------------------------------- |
| enabled       | Normaal            | Ja               | Wanneer die gebruiker dit aanskakel      |
| layoutOnly    | Normaal            | Ja               | Nooit                                    |
| startInLayout | Volskerm           | Ja               | Nooit                                    |
| forced        | Volskerm           | Nee              | Nooit                                    |
| disabled      | Normaal            | Nee              | Nooit                                    |

## Boodskappe

Die ingebedde toepassing gebruik die blaaier se `postMessage`-gebeure. Slegs die direkte ouervenster kan
opdragte stuur. Butterfly lê die ouervenster se HTTP(S)-oorsprong uit die verwyser vas of,
as daar geen HTTP(S)-verwyser is nie, uit die eerste herkende opdrag van die ouervenster.
Boodskappe van ander vensters of veranderde oorspronge word geïgnoreer.

As die blaaier die verwyser weglaat, stuur ’n opdrag soos `getViewState`
sodra die redigeerder gelaai het om kennisgewings te aktiveer. ’n Lêergebaseerde Joplin-paneel
kan ook ’n ondeursigtige oorsprong hê wat as `"null"` aangedui word. Butterfly aanvaar
dié oorsprong net as geen HTTP(S)-oorsprong vasgelê is nie. In dié geval gaan antwoorde,
insluitend dokumentdata, na die direkte ouervenster met `*` as teikenoorsprong
omdat die blaaier nie ’n ondeursigtige oorsprong by die naam kan teiken nie.

Stuur boodskappe na die iframe met
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly stuur
boodskappe in dieselfde formaat na die ouervenster terug:
`{ type: string, message?: unknown }`.

Sien die [voorbeeld van inbedding](/community/embed-example/) vir ’n werkende blad wat boodskappe
na die iframe stuur en vir boodskappe daarvan luister.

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

Om dokumentgrepe in die ingebedde toepassing te laai, stuur ’n skikking van greepwaardes:

```javascript
sendToButterfly('setData', documentBytes);
```

Die aansig is apart van die dokumentgrepe. Om dieselfde kamera-aansig te stoor en te herstel,
versoek `getViewState` en stoor die antwoord saam met die grepe. Gee
albei aan `setData` deur wanneer jy die dokument laai:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Wanneer jy albei in een `setData`-boodskap stuur, word die aansig toegepas nadat
die vervangende dokument gelaai het. Om die huidige ingebedde aansig te skuif sonder om die dokument te vervang,
gebruik eerder `setViewState`.

Om die huidige dokument met ’n nuwe leë dokument te vervang sonder om die
iframe te herlaai, stuur een van dié boodskappe:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Gebeurtenisse

Luister vir gebeure met `window.addEventListener('message', ...)`.

### save

> Die `save`-gebeurtenis vind plaas wanneer die gebruiker op die stoorknoppie klik.

Parameters:

- `message` (tipe `List<int>`): Die dokument se data.

### exit

> Die `exit`-gebeurtenis vind plaas wanneer die gebruiker op die knoppie klik om die toepassing te verlaat.

Parameters:

- `message` (tipe `List<int>`): Die dokument se data.

### change

> Die `change`-gebeurtenis vind plaas wanneer die gebruiker die dokument verander.

Parameters:

- `message` (tipe `List<int>`): Die dokument se data.

### viewChange

> Die `viewChange`-gebeurtenis vind plaas nadat die kameraposisie, zoemvlak of rotasie verander het. Terwyl die aansig beweeg, word vinnig opeenvolgende gebeure saamgevoeg.

Parameters:

- `message` (tipe `Object`): `{ x, y, zoom, rotation }` vir die huidige aansig.

## Metodes

Roep metodes met `iframe.contentWindow.postMessage(...)` aan. Metodes wat data teruggee,
stuur nog ’n boodskap met dieselfde `type` terug.

### getData

> Die `getData`-metode gee die dokument se data terug.

Geen parameters nie.
Gee terug: `List<int>`

### getViewState

> Die `getViewState`-metode gee die huidige kamera-aansig terug.

Geen parameters nie.
Gee terug: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Die `setViewState`-metode skuif die huidige kamera sonder om die dokument te verander.

Parameters:

- `viewState` (tipe `Object`): `{ x, y, zoom, rotation }`. Alle velde is verpligtend en moet eindige getalle wees. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Die `getThumbnail`-metode gee die dokument se vasgelegde kleinkiekie terug sonder om die doek te verwerk.

Gee `"png"` of `{ format: "png" }` deur om ’n Base64-gekodeerde PNG te ontvang. Gee
`"svg"` of `{ format: "svg" }` deur om ’n SVG met die vasgelegde PNG daarin te ontvang.
Die SVG is ’n omhulsel vir ’n rasterprent en bevat geen vektorweergawe nie. As die dokument geen
vasgelegde kleinkiekie het nie, is die antwoord `null`. Gebruik `render` of `renderSVG` om
eerder die huidige doekaansig uit te voer.

Gee terug: `String | null`

### setData

> Die `setData`-metode vervang die dokument of skep ’n nuwe leë dokument as jy `null` deurgee.

Parameters:

- `data` (tipe `List<int> | { data: List<int>, viewState?: Object } | null`): Die dokumentgrepe, ’n objek met die grepe en ’n opsionele kamera-aansig, of `null` om dit terug te stel. ’n Ongeldige aansigtoestand lewer ’n `error`-boodskap en die huidige dokument bly onveranderd.

### reset

> Die `reset`-metode vervang die huidige dokument met ’n nuwe leë dokument.

Geen parameters nie.

### render

> Die `render`-metode gee die dokument as ’n PNG-prent weer.

Alle parameters is opsioneel. Sonder kamera- of grootteparameters voer Butterfly
die huidige sigbare doekaansig uit. Om vanaf die dokument se oorsprong uit te voer,
stel `x: 0`, `y: 0`, `scale: 1` en `rotation: 0` saam met die verlangde
uitvoergrootte in.

Binnemarges vergroot die uitvoer se afmetings. Die finale wydte is `width + left + right`
en die finale hoogte is `height + top + bottom`.

Gee vir sowel `render` as `renderSVG` eindige getalle deur vir die kamera-instellings,
afmetings en binnemarges. Wydte, hoogte en skaal moet groter as nul wees.
Ongeldige opsies of ’n mislukte weergawe lewer ’n `error`-gebeurtenis. Die `message.method` daarvan
identifiseer die opdrag en `message.message` beskryf die probleem.

Parameters:

| Parameter          | Tipe      | Verstek                               | Beskrywing                                                                                                        |
| ------------------ | --------- | ------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Huidige aansig se x                   | Die x-posisie van die uitgevoerde aansig in die dokument.                                         |
| `y`                | `Number`  | Huidige aansig se y                   | Die y-posisie van die uitgevoerde aansig in die dokument.                                         |
| `width`            | `Number`  | Wydte van die huidige sigbare gebied  | Uitvoerwydte in pixels.                                                                           |
| `height`           | `Number`  | Hoogte van die huidige sigbare gebied | Uitvoerhoogte in pixels.                                                                          |
| `scale`            | `Number`  | Huidige zoemvlak                      | Die kamerazoem wat vir die uitvoer gebruik word.                                                  |
| `rotation`         | `Number`  | Huidige rotasie                       | Kamerarotasie in radiale.                                                                         |
| `padding`          | `Object`  | Alle kante `0`                        | Bykomende pixels wat met die velde `top`, `right`, `bottom` en `left` by die uitvoer gevoeg word. |
| `renderBackground` | `Boolean` | `true`                                | Of die dokument se agtergrond ingesluit moet word.                                                |

Gee terug: `String` (prent met Base64-kodering)

### renderSVG

> Die `renderSVG`-metode gee die dokument as ’n SVG-prent weer.

Dit aanvaar dieselfde opsionele aansigparameters as `render`. As jy hulle weglaat, word die huidige sigbare doekaansig uitgevoer.
As jy die kamera uitdruklik op die identiteitstransformasie stel, begin die uitvoer
by die dokument se oorsprong.

Parameters:

| Parameter          | Tipe      | Verstek                               | Beskrywing                                                                                                        |
| ------------------ | --------- | ------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Huidige aansig se x                   | Die x-posisie van die uitgevoerde aansig in die dokument.                                         |
| `y`                | `Number`  | Huidige aansig se y                   | Die y-posisie van die uitgevoerde aansig in die dokument.                                         |
| `width`            | `Number`  | Wydte van die huidige sigbare gebied  | Uitvoerwydte in pixels.                                                                           |
| `height`           | `Number`  | Hoogte van die huidige sigbare gebied | Uitvoerhoogte in pixels.                                                                          |
| `scale`            | `Number`  | Huidige zoemvlak                      | Die kamerazoem wat vir die uitvoer gebruik word.                                                  |
| `rotation`         | `Number`  | Huidige rotasie                       | Kamerarotasie in radiale.                                                                         |
| `padding`          | `Object`  | Alle kante `0`                        | Bykomende pixels wat met die velde `top`, `right`, `bottom` en `left` by die uitvoer gevoeg word. |
| `renderBackground` | `Boolean` | `true`                                | Of die dokument se agtergrond ingesluit moet word.                                                |

Gee terug: `String` (SVG)
