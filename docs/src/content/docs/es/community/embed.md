---
title: Integración
---

Incrustar es una forma sencilla de incluir la aplicación en tu sitio web.
Añade el siguiente código a tu sitio web:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opciones

| Opción     | Tipo                                                                                          | Por defecto | Descripción                                                                                                                                                                                       |
| ---------- | --------------------------------------------------------------------------------------------- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Booleano (true, false)                                                     | true        | Activar guardar. Si está desactivado, sólo se mostrará un botón de salida                                                                                                         |
| editable   | Booleano (true, false)                                                     | true        | Activar la edición. Si está deshabilitado, el documento será de sólo lectura                                                                                                      |
| fullScreen | Cadena de texto (enabled, layoutOnly, startInLayout, forced, disabled)     | enabled     | Configura el comportamiento de la pantalla completa. La aplicación integrada nunca activa automáticamente la pantalla completa del navegador ni del sistema.      |
| language   | String (..., system, user) | user        | Idioma del documento. Si el sistema, el idioma se detectará desde el navegador. Si el usuario, el idioma se ajustará a las preferencias de los usuarios           |
| fileName   | Cadena de texto                                                                               |             | Muestra este nombre de archivo en el título de la aplicación integrada. Solo cambia la presentación. Los metadatos del documento no se modifican. |

### Modos de pantalla completa

| Valor         | Diseño inicial    | Conmutador | Pantalla completa del navegador o del sistema |
| ------------- | ----------------- | ---------- | --------------------------------------------- |
| enabled       | Normal            | Sí         | Cuando lo activa el usuario                   |
| layoutOnly    | Normal            | Sí         | Nunca                                         |
| startInLayout | Pantalla completa | Sí         | Nunca                                         |
| forced        | Pantalla completa | No         | Nunca                                         |
| disabled      | Normal            | No         | Nunca                                         |

## Mensajería

La aplicación integrada usa los eventos `postMessage` del navegador. Solo la ventana superior inmediata puede enviar comandos. Butterfly fija el origen HTTP(S) de la ventana superior a partir de la URL de referencia o, si no hay una referencia HTTP(S), del primer comando reconocido de esa ventana.
Se ignoran los mensajes de otras ventanas o cuyo origen haya cambiado.

Si el navegador omite la URL de referencia, envía un comando como `getViewState` una vez cargado el editor para activar las notificaciones. Un panel de Joplin cargado desde un archivo también puede tener un origen opaco, indicado como `"null"`. Butterfly solo acepta ese origen si no se ha fijado ningún origen HTTP(S). En ese caso, las respuestas, incluidos los datos del documento, se envían a la ventana superior inmediata con `*` como origen de destino, ya que el navegador no puede dirigirse a un origen opaco por su nombre.

Envía mensajes al iframe mediante `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly responde a la ventana principal con mensajes del mismo formato:
`{ type: string, message?: unknown }`.

El [ejemplo de integración](/community/embed-example/) muestra una página que envía mensajes al iframe y escucha sus respuestas.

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

Para cargar los bytes del documento en la aplicación integrada, envía una matriz de valores de bytes.

```javascript
sendToButterfly('setData', documentBytes);
```

La vista es independiente de los bytes del documento. Para guardar y restaurar la misma vista de la cámara, llama a `getViewState` y guarda la respuesta junto con los bytes. Al cargar el documento, pasa ambos a `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Si envías ambos en un solo mensaje `setData`, la vista se aplica después de cargar el nuevo documento. Para desplazar la vista incrustada actual sin sustituir el documento, usa `setViewState`.

Para sustituir el documento actual por uno en blanco sin recargar el iframe, envía uno de los mensajes siguientes.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Eventos

Escucha los eventos con `window.addEventListener('message', ...)`.

### save

> El evento `save` se emite al pulsar el botón de guardar.

Parámetros:

- `message` (tipo `List<int>`) contiene los datos del documento.

### exit

> El evento `exit` se emite al pulsar el botón de salir.

Parámetros:

- `message` (tipo `List<int>`) contiene los datos del documento.

### change

> El evento `change` se emite al modificar el documento.

Parámetros:

- `message` (tipo `List<int>`) contiene los datos del documento.

### viewChange

> El evento `viewChange` se emite al cambiar la posición de la cámara, el zoom o la rotación. Mientras se mueve la vista, los eventos se agrupan y se emiten tras una breve pausa.

Parámetros:

- `message` (tipo `Object`): `{ x, y, zoom, rotation }` de la vista actual.

## Métodos

Llama a los métodos con `iframe.contentWindow.postMessage(...)`. Los métodos que devuelven datos envían otro mensaje con el mismo `type`.

### getData

> El método `getData` devuelve los datos del documento.

No hay parámetros.
Devuelve: `List<int>`

### getViewState

> El método `getViewState` devuelve la vista actual de la cámara.

No hay parámetros.
Devuelve: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> El método `setViewState` mueve la cámara sin modificar el documento.

Parámetros:

- `viewState` (tipo `Object`): `{ x, y, zoom, rotation }`. Todos los campos son obligatorios y deben contener números finitos. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> El método `getThumbnail` devuelve la miniatura capturada del documento sin renderizar el lienzo.

Pasa `"png"` o `{ format: "png" }` para obtener un PNG codificado en Base64. Pasa `"svg"` o `{ format: "svg" }` para obtener un SVG con el PNG capturado.
El SVG contiene una imagen de mapa de bits sin convertirla en gráficos vectoriales. Si no se ha capturado ninguna miniatura del documento, la respuesta es `null`. Para exportar la vista actual del lienzo, usa `render` o `renderSVG`.

Devuelve: `String | null`

### setData

> El método `setData` sustituye el documento o crea uno en blanco si recibe `null`.

Parámetros:

- `data` (tipo `List<int> | { data: List<int>, viewState?: Object } | null`): los bytes del documento, un objeto con los bytes y una vista opcional de la cámara, o `null` para restablecer el documento. Si el estado de la vista no es válido, se devuelve un mensaje `error` y se conserva el documento actual.

### reset

> El método `reset` sustituye el documento actual por uno nuevo en blanco.

No hay parámetros.

### render

> El método `render` genera una imagen PNG del documento.

Todos los parámetros son opcionales. Sin parámetros de cámara ni tamaño, Butterfly exporta la vista actual del lienzo. Para exportar desde el origen del documento, indica `x: 0`, `y: 0`, `scale: 1` y `rotation: 0` junto con el tamaño de salida deseado.

El relleno aumenta las dimensiones de salida. El ancho final es `width + left + right` y la altura final es `height + top + bottom`.

Tanto en `render` como en `renderSVG`, usa números finitos para los ajustes de la cámara, las dimensiones y el relleno. El ancho, la altura y la escala deben ser mayores que cero.
Si las opciones no son válidas o falla el renderizado, se devuelve un evento `error`. El campo `message.method` identifica el comando y `message.message` describe el problema.

Parámetros:

| Parámetro          | Tipo      | Por defecto                     | Descripción                                                                                               |
| ------------------ | --------- | ------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x de la vista actual | Posición horizontal de la vista exportada en el documento.                                |
| `y`                | `Number`  | Coordenada y de la vista actual | Posición vertical de la vista exportada en el documento.                                  |
| `width`            | `Number`  | Ancho de la vista actual        | Ancho de salida en píxeles.                                                               |
| `height`           | `Number`  | Altura de la vista actual       | Altura de salida en píxeles.                                                              |
| `scale`            | `Number`  | Zoom actual                     | Zoom de la cámara usado en la exportación.                                                |
| `rotation`         | `Number`  | Rotación actual                 | Rotación de la cámara en radianes.                                                        |
| `padding`          | `Object`  | `0` en todos los lados          | Píxeles adicionales de salida definidos por los campos `top`, `right`, `bottom` y `left`. |
| `renderBackground` | `Boolean` | `true`                          | Indica si se incluye el fondo del documento.                                              |

Devuelve un valor de tipo `String` (imagen codificada en Base64)

### renderSVG

> El método `renderSVG` genera una imagen SVG del documento.

Acepta los mismos parámetros de vista opcionales que `render`. Si se omiten, se exporta la vista actual del lienzo. Si se aplica explícitamente la transformación identidad a la cámara, la exportación parte del origen del documento.

Parámetros:

| Parámetro          | Tipo      | Por defecto                     | Descripción                                                                                               |
| ------------------ | --------- | ------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x de la vista actual | Posición horizontal de la vista exportada en el documento.                                |
| `y`                | `Number`  | Coordenada y de la vista actual | Posición vertical de la vista exportada en el documento.                                  |
| `width`            | `Number`  | Ancho de la vista actual        | Ancho de salida en píxeles.                                                               |
| `height`           | `Number`  | Altura de la vista actual       | Altura de salida en píxeles.                                                              |
| `scale`            | `Number`  | Zoom actual                     | Zoom de la cámara usado en la exportación.                                                |
| `rotation`         | `Number`  | Rotación actual                 | Rotación de la cámara en radianes.                                                        |
| `padding`          | `Object`  | `0` en todos los lados          | Píxeles adicionales de salida definidos por los campos `top`, `right`, `bottom` y `left`. |
| `renderBackground` | `Boolean` | `true`                          | Indica si se incluye el fondo del documento.                                              |

Devuelve: `String` (SVG)
