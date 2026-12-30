---
title: Einbetten
---

So binden Sie Butterfly in Ihre Website ein.
Fügen Sie dazu den folgenden Code in Ihre Webseite ein.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Optionen

| Option     | Typ                                                                                           | Standard | Beschreibung                                                                                                                                                                                        |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | Speichern aktivieren. Andernfalls wird nur die Schaltfläche zum Beenden angezeigt.                                                                                  |
| editable   | Boolean (true, false)                                                      | true     | Bearbeiten aktivieren. Andernfalls lässt sich das Dokument nur lesen.                                                                                               |
| fullScreen | Zeichenkette (enabled, layoutOnly, startInLayout, forced, disabled)        | enabled  | Legt das Verhalten im Vollbildmodus fest. Eingebettete Apps wechseln nie automatisch in den Vollbildmodus des Browsers oder Betriebssystems.                        |
| language   | String (..., system, user) | user     | Sprache des Dokuments. Bei `system` übernimmt Butterfly die Sprache des Browsers. Bei `user` verwendet Butterfly die vom Benutzer gewählte Sprache. |
| fileName   | Zeichenkette                                                                                  |          | Zeigt diesen Dateinamen im Titel der eingebetteten App an. Das wirkt sich nur auf die Anzeige aus. Die Metadaten des Dokuments bleiben unverändert. |

### Vollbildmodi

| Wert          | Anfängliche Ansicht | Umschalten | Vollbildmodus des Browsers oder Betriebssystems |
| ------------- | ------------------- | ---------- | ----------------------------------------------- |
| enabled       | Normal              | Ja         | Bei manueller Aktivierung                       |
| layoutOnly    | Normal              | Ja         | Nie                                             |
| startInLayout | Vollbild            | Ja         | Nie                                             |
| forced        | Vollbild            | Nein       | Nie                                             |
| disabled      | Normal              | Nein       | Nie                                             |

## Nachrichtenaustausch

Die eingebettete App verwendet `postMessage`-Ereignisse des Browsers. Nur das unmittelbar übergeordnete Fenster kann Befehle senden. Butterfly legt den HTTP(S)-Ursprung des übergeordneten Fensters anhand des Referrers fest. Fehlt ein HTTP(S)-Referrer, verwendet Butterfly den Ursprung des ersten erkannten Befehls aus dem übergeordneten Fenster.
Nachrichten aus anderen Fenstern oder von einem geänderten Ursprung werden ignoriert.

Wenn der Browser keinen Referrer übermittelt, senden Sie nach dem Laden des Editors einen Befehl wie `getViewState`, um Benachrichtigungen zu aktivieren. Bei einem dateibasierten Joplin-Panel kann der Ursprung undurchsichtig sein. Der Browser meldet ihn dann als `"null"`. Butterfly akzeptiert diesen Ursprung nur, wenn noch kein HTTP(S)-Ursprung festgelegt ist. In diesem Fall gehen Antworten einschließlich der Dokumentdaten mit dem Zielursprung `*` an das unmittelbar übergeordnete Fenster, weil der Browser einen undurchsichtigen Ursprung nicht namentlich ansprechen kann.

Senden Sie Nachrichten mit `iframe.contentWindow.postMessage({ type, message }, origin)` an den iframe. Butterfly sendet Nachrichten im selben Format an das übergeordnete Fenster zurück:
`{ type: string, message?: unknown }`.

Das [Einbettungsbeispiel](/community/embed-example/) zeigt eine Seite, die Nachrichten an den iframe sendet und Nachrichten von ihm empfängt.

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

Übergeben Sie die Dokumentdaten als Array von Bytewerten, um sie in die eingebettete App zu laden.

```javascript
sendToButterfly('setData', documentBytes);
```

Die Ansicht wird getrennt von den Dokumentdaten verwaltet. Um dieselbe Kameraansicht zu speichern und wiederherzustellen, rufen Sie `getViewState` auf und speichern Sie die Antwort zusammen mit den Dokumentdaten. Übergeben Sie beim Laden des Dokuments beides an `setData`.

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Wenn Sie beides in einer einzigen `setData`-Nachricht senden, wird die Ansicht nach dem Laden des neuen Dokuments angewendet. Mit `setViewState` verschieben Sie die Ansicht der eingebetteten App, ohne das Dokument zu ersetzen.

Senden Sie eine der folgenden Nachrichten, um das aktuelle Dokument durch ein leeres zu ersetzen, ohne den iframe neu zu laden.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Ereignisse

Registrieren Sie mit `window.addEventListener('message', ...)` einen Ereignislistener.

### save

> Das Ereignis `save` wird ausgelöst, wenn der Benutzer auf die Schaltfläche zum Speichern klickt.

Parameter:

- `message` (Typ `List<int>`) enthält die Dokumentdaten.

### exit

> Das Ereignis `exit` wird ausgelöst, wenn der Benutzer auf die Schaltfläche zum Beenden klickt.

Parameter:

- `message` (Typ `List<int>`) enthält die Dokumentdaten.

### change

> Das Ereignis `change` wird ausgelöst, wenn der Benutzer das Dokument ändert.

Parameter:

- `message` (Typ `List<int>`) enthält die Dokumentdaten.

### viewChange

> Das Ereignis `viewChange` wird nach einer Änderung der Kameraposition, der Zoomstufe oder der Drehung ausgelöst. Während sich die Ansicht bewegt, werden kurz aufeinanderfolgende Ereignisse zusammengefasst.

Parameter:

- `message` (Typ `Object`) enthält `{ x, y, zoom, rotation }` für die aktuelle Ansicht.

## Methoden

Rufen Sie Methoden mit `iframe.contentWindow.postMessage(...)` auf. Methoden mit einem Rückgabewert senden eine weitere Nachricht mit demselben `type` zurück.

### getData

> Die Methode `getData` gibt die Daten des Dokuments zurück.

Keine Parameter.
Rückgabe: `List<int>`

### getViewState

> Die Methode `getViewState` gibt die aktuelle Kameraansicht zurück.

Keine Parameter.
Rückgabewert: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` und `y` sind die Dokumentkoordinaten des Ursprungs der Ansicht. Der Drehwinkel `rotation` wird im Bogenmaß angegeben. Der Skalierungsfaktor `zoom` liegt standardmäßig zwischen `0.1` und `10`. Ist das Experiment „Unendlicher Zoom“ aktiviert, reicht der Bereich von `1e-8` bis `1e12`.

### setViewState

> Die Methode `setViewState` verschiebt die Kamera, ohne das Dokument zu verändern.

Parameter:

- `viewState` (Typ `Object`): `{ x, y, zoom, rotation }`. Alle Felder sind Pflichtfelder und müssen endliche Zahlen enthalten. Für `setViewState` und `setData` muss `zoom` innerhalb des unter [getViewState](#getviewstate) beschriebenen aktiven Bereichs liegen.

### getThumbnail

> Die Methode `getThumbnail` gibt das gespeicherte Vorschaubild des Dokuments zurück, ohne die Leinwand neu zu rendern.

Übergeben Sie `"png"` oder `{ format: "png" }`, um ein Base64-kodiertes PNG zu erhalten. Übergeben Sie `"svg"` oder `{ format: "svg" }`, um ein SVG mit dem aufgenommenen PNG zu erhalten.
Das SVG bettet ein Rasterbild ein. Die Grafik wird dabei nicht vektorisiert. Wenn für das Dokument kein Vorschaubild aufgenommen wurde, lautet die Antwort `null`. Mit `render` oder `renderSVG` exportieren Sie stattdessen die aktuelle Ansicht der Leinwand.

Rückgabewert: `String | null`

### setData

> Die Methode `setData` ersetzt das Dokument. Wenn Sie `null` übergeben, erstellt sie ein neues, leeres Dokument.

Parameter:

- `data` (Typ `List<int> | { data: List<int>, viewState?: Object } | null`) enthält die Dokumentdaten als Bytes, ein Objekt mit den Bytes und einer optionalen Kameraansicht oder `null` zum Zurücksetzen. Bei ungültigen Ansichtsdaten erhält der Aufrufer eine `error`-Nachricht. Das aktuelle Dokument bleibt erhalten.

### reset

> Die Methode `reset` ersetzt das aktuelle Dokument durch ein neues, leeres Dokument.

Keine Parameter.

### render

> Die Methode `render` rendert das Dokument als PNG-Bild.

Alle Parameter sind optional. Ohne Angaben zu Kamera oder Größe exportiert Butterfly den gerade sichtbaren Ausschnitt der Leinwand. Um vom Dokumentursprung aus zu exportieren, geben Sie neben der gewünschten Ausgabegröße die Werte `x: 0`, `y: 0`, `scale: 1` und `rotation: 0` an.

Der Innenabstand vergrößert die Ausgabe. Die endgültige Breite beträgt `width + left + right`, die endgültige Höhe `height + top + bottom`.

Übergeben Sie für Kameraeinstellungen, Abmessungen und Innenabstand sowohl bei `render` als auch bei `renderSVG` endliche Zahlen. Breite, Höhe und Skalierungsfaktor müssen größer als null sein.
Bei ungültigen Optionen oder einem Fehler beim Rendern wird ein `error`-Ereignis ausgelöst. `message.method` benennt den Befehl und `message.message` beschreibt das Problem.

Parameter:

| Parameter          | Typ       | Standard                             | Beschreibung                                                                                                     |
| ------------------ | --------- | ------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuelle x-Position der Ansicht      | x-Position der exportierten Ansicht im Dokument.                                                 |
| `y`                | `Number`  | Aktuelle y-Position der Ansicht      | y-Position der exportierten Ansicht im Dokument.                                                 |
| `width`            | `Number`  | Aktuelle Breite des Ansichtsbereichs | Ausgabebreite in Pixeln.                                                                         |
| `height`           | `Number`  | Aktuelle Höhe des Ansichtsbereichs   | Ausgabehöhe in Pixeln.                                                                           |
| `scale`            | `Number`  | Aktuelle Zoomstufe                   | Zoomstufe der Kamera für den Export.                                                             |
| `rotation`         | `Number`  | Aktuelle Drehung                     | Drehwinkel der Kamera im Bogenmaß.                                                               |
| `padding`          | `Object`  | Auf allen Seiten `0`                 | Zusätzliche Ausgabepixel, die Sie über die Felder `top`, `right`, `bottom` und `left` festlegen. |
| `renderBackground` | `Boolean` | `true`                               | Legt fest, ob der Dokumenthintergrund mit exportiert wird.                                       |

Rückgabe: `String` (Base64-kodiertes Bild)

### renderSVG

> Die Methode `renderSVG` rendert das Dokument als SVG-Bild.

Die Methode akzeptiert dieselben optionalen Ansichtsparameter wie `render`. Ohne diese Parameter wird der aktuell sichtbare Ausschnitt exportiert. Mit einer explizit angegebenen Identitätstransformation für die Kamera beginnt der Export am Dokumentursprung.

Parameter:

| Parameter          | Typ       | Standard                             | Beschreibung                                                                                                     |
| ------------------ | --------- | ------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Aktuelle x-Position der Ansicht      | x-Position der exportierten Ansicht im Dokument.                                                 |
| `y`                | `Number`  | Aktuelle y-Position der Ansicht      | y-Position der exportierten Ansicht im Dokument.                                                 |
| `width`            | `Number`  | Aktuelle Breite des Ansichtsbereichs | Ausgabebreite in Pixeln.                                                                         |
| `height`           | `Number`  | Aktuelle Höhe des Ansichtsbereichs   | Ausgabehöhe in Pixeln.                                                                           |
| `scale`            | `Number`  | Aktuelle Zoomstufe                   | Zoomstufe der Kamera für den Export.                                                             |
| `rotation`         | `Number`  | Aktuelle Drehung                     | Drehwinkel der Kamera im Bogenmaß.                                                               |
| `padding`          | `Object`  | Auf allen Seiten `0`                 | Zusätzliche Ausgabepixel, die Sie über die Felder `top`, `right`, `bottom` und `left` festlegen. |
| `renderBackground` | `Boolean` | `true`                               | Legt fest, ob der Dokumenthintergrund mit exportiert wird.                                       |

Rückgabe: `String` (SVG)
