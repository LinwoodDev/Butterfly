---
title: Ugrađivanje
---

Ugrađivanjem možete lako da uključite aplikaciju u svoj veb-sajt.
Dodajte sledeći kôd na svoj sajt:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opcije

| Opcija     | Tip                                                                                           | Podrazumevano | Opis                                                                                                                                                                         |
| ---------- | --------------------------------------------------------------------------------------------- | ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true          | Omogućava čuvanje. Ako je isključeno, prikazuje se samo dugme za izlaz                                                                                       |
| editable   | Boolean (true, false)                                                      | true          | Omogućava uređivanje. Ako je isključeno, dokument može samo da se čita                                                                                       |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled       | Podešava ponašanje prikaza preko celog ekrana. Ugrađene aplikacije nikada ne prelaze automatski u režim celog ekrana pregledača ili sistema                  |
| language   | String (..., system, user) | user          | Jezik dokumenta. Ako je vrednost system, jezik se određuje prema pregledaču. Ako je vrednost user, koristi se jezik koji je korisnik izabrao |
| fileName   | String                                                                                        |               | Prikazuje ovaj naziv datoteke u naslovu ugrađene aplikacije. Služi samo za prikaz i ne menja metapodatke dokumenta                                           |

### Režimi celog ekrana

| Vrednost      | Početni raspored | Prekidač | Ceo ekran pregledača ili sistema |
| ------------- | ---------------- | -------- | -------------------------------- |
| enabled       | Normalno         | Da       | Kada korisnik uključi opciju     |
| layoutOnly    | Normalno         | Da       | Nikada                           |
| startInLayout | Ceo ekran        | Da       | Nikada                           |
| forced        | Ceo ekran        | Ne       | Nikada                           |
| disabled      | Normalno         | Ne       | Nikada                           |

## Razmena poruka

Ugrađena aplikacija koristi događaje `postMessage` iz pregledača. Samo neposredno nadređeni prozor može
da šalje komande. Butterfly utvrđuje HTTP(S) poreklo nadređenog prozora na osnovu adrese upućivača ili,
ako HTTP(S) adresa upućivača nije dostupna, prve prepoznate komande tog prozora.
Poruke iz drugih prozora ili sa izmenjenim poreklom se zanemaruju.

Ako pregledač izostavi adresu upućivača, pošaljite komandu poput `getViewState`
čim se uređivač učita da biste omogućili obaveštenja. Joplin panel zasnovan na datoteci
takođe može imati neprozirno poreklo, prijavljeno kao `"null"`. Butterfly prihvata
takvo poreklo samo ako HTTP(S) poreklo nije već utvrđeno. U tom slučaju odgovori,
uključujući podatke dokumenta, idu neposredno nadređenom prozoru sa ciljnim poreklom `*`
jer pregledač ne može da odredi neprozirno poreklo po imenu.

Šaljite poruke okviru iframe pomoću poziva
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly šalje
poruke nazad nadređenom prozoru u istom obliku:
`{ type: string, message?: unknown }`.

Pogledajte [primer ugrađivanja](/community/embed-example/) na stranici koja šalje
poruke okviru iframe i osluškuje poruke iz njega.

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

Da biste učitali bajtove dokumenta u ugrađenu aplikaciju, pošaljite niz vrednosti bajtova:

```javascript
sendToButterfly('setData', documentBytes);
```

Prikaz je odvojen od bajtova dokumenta. Da biste sačuvali i vratili isti
prikaz kamere, pozovite `getViewState` i sačuvajte odgovor uz bajtove. Pri učitavanju dokumenta
prosledite oba podatka metodi `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Ako oba podatka pošaljete u jednoj poruci `setData`, prikaz će se primeniti po učitavanju
zamenskog dokumenta. Da biste pomerili prikaz ugrađene aplikacije bez zamene dokumenta, koristite
`setViewState`.

Da biste zamenili trenutni dokument novim praznim dokumentom bez ponovnog učitavanja
okvira iframe, pošaljite jednu od sledećih poruka:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Događaji

Osluškujte događaje pomoću `window.addEventListener('message', ...)`.

### save

> Događaj `save` se šalje kada korisnik klikne na dugme za čuvanje.

Parametri:

- `message` (tip `List<int>`): podaci dokumenta.

### exit

> Događaj `exit` se šalje kada korisnik klikne na dugme za izlaz.

Parametri:

- `message` (tip `List<int>`): podaci dokumenta.

### change

> Događaj `change` se šalje kada korisnik izmeni dokument.

Parametri:

- `message` (tip `List<int>`): podaci dokumenta.

### viewChange

> Događaj `viewChange` se šalje nakon promene položaja, uvećanja ili rotacije kamere. Dok se prikaz pomera, slanje događaja se odlaže do pauze u kretanju.

Parametri:

- `message` (tip `Object`): `{ x, y, zoom, rotation }` za trenutni prikaz.

## Metode

Pozivajte metode pomoću `iframe.contentWindow.postMessage(...)`. Metode koje vraćaju
podatke šalju još jednu poruku sa istom vrednošću polja `type`.

### getData

> Metoda `getData` vraća podatke dokumenta.

Nema parametara.
Vraća: `List<int>`

### getViewState

> Metoda `getViewState` vraća trenutni prikaz kamere.

Nema parametara.
Vraća: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metoda `setViewState` pomera trenutnu kameru bez promene dokumenta.

Parametri:

- `viewState` (tip `Object`): `{ x, y, zoom, rotation }`. Sva polja su obavezna i moraju sadržati konačne brojeve. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metoda `getThumbnail` vraća snimljenu sličicu dokumenta bez iscrtavanja platna.

Prosledite `"png"` ili `{ format: "png" }` da biste dobili PNG kodiran u formatu Base64. Prosledite
`"svg"` ili `{ format: "svg" }` da biste dobili SVG koji sadrži snimljeni PNG.
SVG je omotač rasterske slike i ne predstavlja vektorski prikaz. Ako dokument nema
snimljenu sličicu, odgovor je `null`. Za izvoz trenutnog prikaza platna
koristite `render` ili `renderSVG`.

Vraća: `String | null`

### setData

> Metoda `setData` zamenjuje dokument, a ako joj prosledite `null`, pravi novi prazan dokument.

Parametri:

- `data` (tip `List<int> | { data: List<int>, viewState?: Object } | null`): bajtovi dokumenta, objekat koji sadrži bajtove i opcioni prikaz kamere ili `null` za vraćanje na početno stanje. Neispravna stanja prikaza vraćaju poruku `error` i ostavljaju trenutni dokument nepromenjen.

### reset

> Metoda `reset` zamenjuje trenutni dokument novim praznim dokumentom.

Nema parametara.

### render

> Metoda `render` iscrtava dokument kao PNG sliku.

Svi parametri su opcioni. Bez parametara kamere ili veličine, Butterfly
izvozi trenutno vidljivi deo platna. Za izvoz od koordinatnog početka dokumenta,
postavite `x: 0`, `y: 0`, `scale: 1` i `rotation: 0` zajedno sa željenom
veličinom izlaza.

Unutrašnje margine povećavaju dimenzije izlaza. Konačna širina je `width + left + right`,
a konačna visina `height + top + bottom`.

Za `render` i `renderSVG` prosledite konačne brojeve za podešavanja kamere,
dimenzije i unutrašnje margine. Širina, visina i faktor uvećanja moraju biti veći od nule.
Neispravne opcije ili neuspešno iscrtavanje vraćaju događaj `error`. Njegovo polje `message.method`
određuje komandu, a `message.message` opisuje problem.

Parametri:

| Parametar          | Tip       | Podrazumevano                  | Opis                                                                                       |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------------------------ |
| `x`                | `Number`  | Koordinata x trenutnog prikaza | Položaj izvezenog prikaza po osi x u dokumentu.                            |
| `y`                | `Number`  | Koordinata y trenutnog prikaza | Položaj izvezenog prikaza po osi y u dokumentu.                            |
| `width`            | `Number`  | Trenutna širina vidljivog dela | Širina izlaza u pikselima.                                                 |
| `height`           | `Number`  | Trenutna visina vidljivog dela | Visina izlaza u pikselima.                                                 |
| `scale`            | `Number`  | Trenutno uvećanje              | Uvećanje kamere za izvoz.                                                  |
| `rotation`         | `Number`  | Trenutna rotacija              | Rotacija kamere u radijanima.                                              |
| `padding`          | `Object`  | Sve strane `0`                 | Dodatni pikseli izlaza određeni poljima `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                         | Da li uključiti pozadinu dokumenta.                                        |

Vraća: `String` (slika kodirana u formatu Base64)

### renderSVG

> Metoda `renderSVG` iscrtava dokument kao SVG sliku.

Prihvata iste opcione parametre prikaza kao `render`. Ako ih izostavite, izvozi se
trenutno vidljivi deo platna. Ako izričito podesite kameru bez transformacije, izvoz
počinje od koordinatnog početka dokumenta.

Parametri:

| Parametar          | Tip       | Podrazumevano                  | Opis                                                                                       |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------------------------ |
| `x`                | `Number`  | Koordinata x trenutnog prikaza | Položaj izvezenog prikaza po osi x u dokumentu.                            |
| `y`                | `Number`  | Koordinata y trenutnog prikaza | Položaj izvezenog prikaza po osi y u dokumentu.                            |
| `width`            | `Number`  | Trenutna širina vidljivog dela | Širina izlaza u pikselima.                                                 |
| `height`           | `Number`  | Trenutna visina vidljivog dela | Visina izlaza u pikselima.                                                 |
| `scale`            | `Number`  | Trenutno uvećanje              | Uvećanje kamere za izvoz.                                                  |
| `rotation`         | `Number`  | Trenutna rotacija              | Rotacija kamere u radijanima.                                              |
| `padding`          | `Object`  | Sve strane `0`                 | Dodatni pikseli izlaza određeni poljima `top`, `right`, `bottom` i `left`. |
| `renderBackground` | `Boolean` | `true`                         | Da li uključiti pozadinu dokumenta.                                        |

Vraća: `String` (SVG)
