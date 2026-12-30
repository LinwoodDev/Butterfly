---
title: Upota
---

Upottamalla voit helposti lisätä sovelluksen verkkosivustollesi.
Lisää sivustollesi seuraava koodi:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Valinnat

| Valinta    | Tyyppi                                                                                        | Oletus  | Kuvaus                                                                                                                                                       |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| save       | Boolean (true, false)                                                      | true    | Salli tallentaminen. Jos asetus on pois käytöstä, vain poistumispainike näkyy                                                                |
| editable   | Boolean (true, false)                                                      | true    | Salli muokkaaminen. Jos asetus on pois käytöstä, asiakirjaa voi vain lukea                                                                   |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | Määritä koko näytön tilan toiminta. Upotus ei koskaan siirry automaattisesti selaimen tai järjestelmän koko näytön tilaan                    |
| language   | String (..., system, user) | user    | Asiakirjan kieli. Arvolla system kieli tunnistetaan selaimen perusteella. Arvolla user käytetään käyttäjän valitsemaa kieltä |
| fileName   | String                                                                                        |         | Näytä tämä tiedostonimi upotuksen otsikossa. Nimi vaikuttaa vain näkymään eikä muuta asiakirjan metatietoja                                  |

### Koko näytön tilat

| Arvo          | Alkuasettelu | Kytkin | Selaimen tai järjestelmän koko näytön tila |
| ------------- | ------------ | ------ | ------------------------------------------ |
| enabled       | Normaali     | Kyllä  | Kun käyttäjä ottaa sen käyttöön            |
| layoutOnly    | Normaali     | Kyllä  | Ei koskaan                                 |
| startInLayout | Koko näyttö  | Kyllä  | Ei koskaan                                 |
| forced        | Koko näyttö  | Ei     | Ei koskaan                                 |
| disabled      | Normaali     | Ei     | Ei koskaan                                 |

## Viestinvälitys

Upotus käyttää selaimen `postMessage`-tapahtumia. Vain välitön pääikkuna voi
lähettää komentoja. Butterfly lukitsee pääikkunan HTTP(S)-alkuperän viittaustiedon perusteella tai,
jos HTTP(S)-viittaustietoa ei ole, pääikkunan ensimmäisen tunnistetun komennon perusteella.
Muista ikkunoista tai muuttuneista alkuperistä tulevat viestit ohitetaan.

Jos selain jättää viittaustiedon pois, ota ilmoitukset käyttöön lähettämällä esimerkiksi
komento `getViewState` heti muokkaimen latauduttua. Myös tiedostopohjaisen Joplin-paneelin alkuperä voi olla läpinäkymätön,
jolloin sen arvoksi ilmoitetaan `"null"`. Butterfly hyväksyy tällaisen alkuperän vain,
jos HTTP(S)-alkuperää ei ole lukittu. Tällöin vastaukset, myös asiakirjan tiedot, lähetetään välittömään pääikkunaan
käyttäen kohdealkuperää `*`, koska selain ei voi kohdistaa viestejä
läpinäkymättömään alkuperään nimellä.

Lähetä viestejä iframe-kehykseen kutsulla
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly lähettää viestit takaisin pääikkunaan
samassa muodossa:
`{ type: string, message?: unknown }`.

[Upotusesimerkissä](/community/embed-example/) voit kokeilla sivua, joka lähettää viestejä
iframe-kehykseen ja kuuntelee sieltä tulevia viestejä.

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

Lataa asiakirjan tavut upotukseen lähettämällä tavuarvot taulukkona:

```javascript
sendToButterfly('setData', documentBytes);
```

Näkymä pidetään erillään asiakirjan tavuista. Jos haluat tallentaa ja palauttaa saman kameranäkymän,
kutsu metodia `getViewState` ja tallenna vastaus tavujen kanssa. Anna molemmat metodille `setData`,
kun lataat asiakirjan:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Kun lähetät molemmat samassa `setData`-viestissä, näkymä otetaan käyttöön
korvaavan asiakirjan latauduttua. Voit siirtää upotuksen nykyistä näkymää korvaamatta asiakirjaa
käyttämällä metodia `setViewState`.

Jos haluat korvata nykyisen asiakirjan uudella tyhjällä asiakirjalla lataamatta
iframe-kehystä uudelleen, lähetä jompikumpi seuraavista viesteistä:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Tapahtumat

Kuuntele tapahtumia kutsulla `window.addEventListener('message', ...)`.

### save

> Tapahtuma `save` lähetetään, kun käyttäjä napsauttaa tallennuspainiketta.

Parametrit:

- `message` (tyyppi `List<int>`): asiakirjan tiedot.

### exit

> Tapahtuma `exit` lähetetään, kun käyttäjä napsauttaa poistumispainiketta.

Parametrit:

- `message` (tyyppi `List<int>`): asiakirjan tiedot.

### change

> Tapahtuma `change` lähetetään, kun käyttäjä muuttaa asiakirjaa.

Parametrit:

- `message` (tyyppi `List<int>`): asiakirjan tiedot.

### viewChange

> Tapahtuma `viewChange` lähetetään, kun kameran sijainti, zoomaus tai kierto muuttuu. Näkymän liikkuessa peräkkäiset tapahtumat yhdistetään.

Parametrit:

- `message` (tyyppi `Object`): nykyisen näkymän arvot `{ x, y, zoom, rotation }`.

## Metodit

Kutsu metodeja komennolla `iframe.contentWindow.postMessage(...)`. Tietoja palauttavat metodit lähettävät vastausviestin,
jossa on sama `type`.

### getData

> Metodi `getData` palauttaa asiakirjan tiedot.

Ei parametreja.
Palauttaa: `List<int>`

### getViewState

> Metodi `getViewState` palauttaa nykyisen kameranäkymän.

Ei parametreja.
Palauttaa: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metodi `setViewState` siirtää nykyistä kameraa muuttamatta asiakirjaa.

Parametrit:

- `viewState` (tyyppi `Object`): `{ x, y, zoom, rotation }`. Kaikki kentät ovat pakollisia, ja niiden arvon on oltava äärellinen luku. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metodi `getThumbnail` palauttaa asiakirjasta tallennetun pikkukuvan renderöimättä piirtoaluetta.

Anna arvoksi `"png"` tai `{ format: "png" }` saadaksesi Base64-koodatun PNG-kuvan. Anna arvoksi
`"svg"` tai `{ format: "svg" }` saadaksesi tallennetun PNG-kuvan sisältävän SVG-kuvan.
SVG sisältää rasterikuvan, joten kyseessä ei ole vektorigrafiikka. Jos asiakirjasta ei ole tallennettu pikkukuvaa,
vastaus on `null`. Jos haluat viedä piirtoalueen nykyisen näkymän,
käytä metodia `render` tai `renderSVG`.

Palauttaa: `String | null`

### setData

> Metodi `setData` korvaa asiakirjan tai luo uuden tyhjän asiakirjan, jos annat arvoksi `null`.

Parametrit:

- `data` (tyyppi `List<int> | { data: List<int>, viewState?: Object } | null`): asiakirjan tavut, tavut ja valinnaisen kameranäkymän sisältävä objekti tai `null` asiakirjan nollaamiseksi. Virheellinen näkymän tila palauttaa `error`-viestin ja jättää nykyisen asiakirjan ennalleen.

### reset

> Metodi `reset` korvaa nykyisen asiakirjan uudella tyhjällä asiakirjalla.

Ei parametreja.

### render

> Metodi `render` renderöi asiakirjan PNG-kuvaksi.

Kaikki parametrit ovat valinnaisia. Jos kamera- ja kokoparametreja ei anneta, Butterfly vie
piirtoalueen nykyisen näkyvän osan. Jos haluat aloittaa viennin asiakirjan origosta,
määritä haluamasi kuvan koon lisäksi `x: 0`, `y: 0`, `scale: 1` ja `rotation: 0`.

Reunukset kasvattavat kuvan mittoja. Lopullinen leveys on `width + left + right`
ja lopullinen korkeus `height + top + bottom`.

Anna sekä metodille `render` että metodille `renderSVG` kamera-asetukset,
mitat ja reunukset äärellisinä lukuina. Leveyden, korkeuden ja mittakaavan on oltava suurempia kuin nolla.
Virheelliset asetukset tai epäonnistunut renderöinti palauttavat `error`-tapahtuman. Sen kenttä `message.method` yksilöi komennon,
ja `message.message` kuvaa ongelman.

Parametrit:

| Parametri          | Tyyppi    | Oletus                   | Kuvaus                                                                           |
| ------------------ | --------- | ------------------------ | -------------------------------------------------------------------------------- |
| `x`                | `Number`  | Nykyisen näkymän x       | Vietävän näkymän x-koordinaatti asiakirjassa.                    |
| `y`                | `Number`  | Nykyisen näkymän y       | Vietävän näkymän y-koordinaatti asiakirjassa.                    |
| `width`            | `Number`  | Nykyisen näkymän leveys  | Tuloksen leveys pikseleinä.                                      |
| `height`           | `Number`  | Nykyisen näkymän korkeus | Tuloksen korkeus pikseleinä.                                     |
| `scale`            | `Number`  | Nykyinen zoomaus         | Viennissä käytettävä kameran zoomaus.                            |
| `rotation`         | `Number`  | Nykyinen kierto          | Kameran kiertokulma radiaaneina.                                 |
| `padding`          | `Object`  | Kaikki reunat `0`        | Kentillä `top`, `right`, `bottom` ja `left` lisättävät pikselit. |
| `renderBackground` | `Boolean` | `true`                   | Sisällytetäänkö asiakirjan tausta.                               |

Paluuarvo: `String` (Base64-koodattu kuva)

### renderSVG

> Metodi `renderSVG` renderöi asiakirjan SVG-kuvaksi.

Se hyväksyy samat valinnaiset näkymäparametrit kuin `render`. Jos jätät ne pois, viennissä käytetään piirtoalueen nykyistä näkyvää osaa.
Jos asetat kameran erikseen identiteettimuunnokseen, vienti alkaa asiakirjan origosta.

Parametrit:

| Parametri          | Tyyppi    | Oletus                   | Kuvaus                                                                           |
| ------------------ | --------- | ------------------------ | -------------------------------------------------------------------------------- |
| `x`                | `Number`  | Nykyisen näkymän x       | Vietävän näkymän x-koordinaatti asiakirjassa.                    |
| `y`                | `Number`  | Nykyisen näkymän y       | Vietävän näkymän y-koordinaatti asiakirjassa.                    |
| `width`            | `Number`  | Nykyisen näkymän leveys  | Tuloksen leveys pikseleinä.                                      |
| `height`           | `Number`  | Nykyisen näkymän korkeus | Tuloksen korkeus pikseleinä.                                     |
| `scale`            | `Number`  | Nykyinen zoomaus         | Viennissä käytettävä kameran zoomaus.                            |
| `rotation`         | `Number`  | Nykyinen kierto          | Kameran kiertokulma radiaaneina.                                 |
| `padding`          | `Object`  | Kaikki reunat `0`        | Kentillä `top`, `right`, `bottom` ja `left` lisättävät pikselit. |
| `renderBackground` | `Boolean` | `true`                   | Sisällytetäänkö asiakirjan tausta.                               |

Palauttaa: `String` (SVG)
