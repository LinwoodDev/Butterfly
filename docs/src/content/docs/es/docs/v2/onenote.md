---
title: Importar desde Microsoft OneNote
---

:::note
Esta función está disponible a partir de Butterfly 2.6.0-beta.1.
:::

Butterfly puede convertir secciones y blocs de notas empaquetados de Microsoft OneNote en documentos de Butterfly.

## Tipos de archivo compatibles

Butterfly admite los siguientes formatos de OneNote.

- `.one` — una sola sección de OneNote
- `.onepkg` — un bloc de notas empaquetado con varias secciones y grupos de secciones

Para transferir un bloc de notas completo, el formato más práctico suele ser `.onepkg`. Usa `.one` para transferir una sola sección.

Por ahora, Butterfly no importa directamente archivos `.onetoc2` sueltos ni archivos ZIP descargados desde OneNote para la Web.

:::note
Conserva los archivos originales de OneNote hasta revisar el documento importado.
La importación convierte los datos y algunas funciones de OneNote no se pueden reproducir exactamente en Butterfly.
:::

## Exportar desde la aplicación de escritorio de OneNote

Estas instrucciones se aplican a la versión de escritorio de OneNote para Windows que se incluye con Microsoft 365 y las versiones de escritorio recientes de Microsoft Office.

Antes de exportar, espera a que OneNote termine de sincronizar el bloc de notas. Esto es especialmente importante para los blocs de notas guardados en OneDrive o SharePoint.

### Exportar un bloc de notas completo

1. Abre el bloc de notas en la aplicación de escritorio de OneNote.
2. Selecciona **Archivo** en la esquina superior izquierda.
3. Selecciona **Exportar**.
4. En **Exportar actual**, selecciona **Bloc de notas**.
5. En **Seleccionar formato**, elige **Paquete de OneNote (`*.onepkg`)**.
6. Selecciona **Exportar**.
7. Elige una carpeta local y escribe un nombre para el archivo exportado.
8. Selecciona **Guardar**.

Ya puedes importar en Butterfly el archivo `.onepkg` resultante.

El paquete incluye las secciones y los grupos de secciones del bloc de notas. Butterfly usa esta estructura para nombrar y organizar las páginas importadas.

:::note
Los formatos disponibles pueden variar según la versión de OneNote. Si no aparece **Paquete de OneNote (`*.onepkg`)**, exporta cada sección por separado como archivo `.one` siguiendo las instrucciones de abajo.
:::

### Exportar una sola sección

1. Abre el bloc de notas en la aplicación de escritorio de OneNote.

2. Selecciona la sección que quieras exportar.

3. Selecciona **Archivo**.

4. Selecciona **Exportar**.

5. En **Exportar actual**, selecciona **Sección**.

6. En **Seleccionar formato**, elige **Sección de OneNote (`*.one`)**.

   Según la versión de OneNote, esta opción puede llamarse **Sección de OneNote 2010–2016 (`*.one`)**.

7. Selecciona **Exportar**.

8. Elige una carpeta local y escribe un nombre para la sección.

9. Selecciona **Guardar**.

Repite estos pasos con cada sección que quieras transferir a Butterfly.

Exportar las secciones por separado no conserva toda la jerarquía del bloc de notas en un único archivo. Cada archivo `.one` se importa por separado.

### Evita el PDF para la importación desde OneNote

OneNote también ofrece formatos de exportación como PDF y XPS. Estos formatos guardan la representación visual de las páginas sin la estructura original de OneNote.

Elige `.one` o `.onepkg` para que Butterfly convierta contenido editable como texto, escritura a mano, imágenes, tablas y archivos adjuntos.

Importa un PDF solo si te basta con una representación visual no editable de las páginas de OneNote.

## Descargar un bloc de notas desde OneNote para la Web

Microsoft también permite descargar blocs de notas desde OneNote para la Web.

Por ahora, este método solo funciona con blocs de notas guardados en una cuenta personal de OneDrive. No está disponible para cuentas profesionales o educativas de OneDrive ni para SharePoint.

1. Abre OneNote para la Web en un navegador.
2. Busca el bloc de notas en la lista.
3. Haz clic con el botón derecho en el bloc de notas.
4. Selecciona **Exportar bloc de notas**.
5. Confirma la exportación.
6. Espera a que termine la descarga.
7. Descomprime el archivo ZIP descargado.

El bloc de notas extraído suele contener un archivo `.one` por sección y un índice `.onetoc2`.

Butterfly aún no puede importar directamente el ZIP descargado ni el archivo `.onetoc2`. Importa los archivos de sección `.one` de uno en uno.

Para importar el bloc de notas completo y conservar mejor su estructura, usa la exportación `.onepkg` de la aplicación de escritorio para Windows siempre que esté disponible.

## Importar el archivo en Butterfly

1. Abre Butterfly.
2. Abre un documento de Butterfly o crea uno nuevo.
3. Abre el cuadro de diálogo **Añadir**.
4. Selecciona **OneNote**.
5. Elige el archivo `.one` o `.onepkg` exportado.
6. Espera a que Butterfly lea y convierta el archivo.
7. Si aparecen diálogos sobre impresiones XPS incrustadas, sigue las instrucciones.
8. Revisa las páginas importadas.

Un archivo `.one` corresponde a una sección. Un archivo `.onepkg` puede contener varias secciones y grupos de secciones.

Butterfly crea una página por cada página compatible de OneNote e intenta conservar los siguientes contenidos.

- Texto y formato básico de texto enriquecido
- Escritura a mano y trazos de tinta
- Imágenes
- Tablas
- Archivos adjuntos
- Páginas de documentos impresos cuyos datos XPS puedan convertirse en PDF

Los nombres de las secciones y los grupos de secciones forman parte de las rutas de las páginas importadas en Butterfly.

## Límites de la importación

OneNote y Butterfly usan modelos de documento distintos. Por eso no se garantiza una copia de cada página idéntica píxel a píxel ni totalmente editable.

Tras la importación, comprueba especialmente lo siguiente.

- Posición del texto y saltos de línea
- Fuentes que faltan en el dispositivo actual
- Formatos complejos
- Tablas y contenido anidado
- Ecuaciones y objetos de OneNote poco habituales
- Archivos incrustados
- Fondos de página
- Documentos impresos
- Enlaces internos entre páginas de OneNote
- Secciones cifradas o protegidas con contraseña

Los objetos de OneNote desconocidos o no compatibles pueden omitirse. También pueden guardarse avisos del analizador junto con el documento o la página importados.

Importar blocs de notas grandes puede llevar tiempo. Los blocs con muchas imágenes, archivos adjuntos o documentos impresos también necesitan más memoria y espacio en disco.

## Documentos impresos y archivos XPS

OneNote puede guardar las impresiones insertadas como archivos XPS. Butterfly las muestra como elementos PDF, por lo que primero debe convertir los datos XPS en PDF.

### Conversión automática

En las aplicaciones nativas de escritorio, Butterfly intenta primero ejecutar el siguiente comando.

```text
xpstopdf
```

La conversión automática solo funciona si `xpstopdf` está instalado y disponible a través de la variable `PATH` del sistema.

Si no encuentra el comando o falla la conversión, Butterfly abre el diálogo de conversión manual.

La versión web de Butterfly no admite la conversión automática de XPS.

### Conversión manual

Si Butterfly te pide que conviertas manualmente una impresión XPS, sigue estos pasos.

1. Selecciona **Convert manually** (Convertir manualmente).
2. Selecciona **Export XPS** (Exportar XPS).
3. Guarda el archivo `.xps` exportado en un lugar fácil de encontrar.
4. Convierte el archivo XPS en PDF con una aplicación externa.
5. Vuelve a Butterfly.
6. Selecciona **Select converted PDF** (Seleccionar el PDF convertido).
7. Elige el archivo PDF correspondiente.

Butterfly comprueba que el archivo seleccionado parezca un PDF válido antes de continuar con la importación.

Si cancelas la selección de archivo, vuelves al diálogo de conversión sin cancelar toda la importación de OneNote.

También puedes elegir entre estas opciones.

- **Skip this file** — omitir solo la impresión actual
- **Skip all XPS files** — omitir las impresiones XPS restantes e importar el resto del bloc de notas
- **Export XPS again** — guardar otra copia del archivo XPS actual

Si omites una impresión XPS, Butterfly sigue importando la página de OneNote correspondiente y el resto del bloc. Solo se omite la impresión afectada.

:::caution[MuPDF y los archivos XPS de OneNote]
MuPDF no procesa correctamente los archivos XPS generados o incrustados por OneNote.

No utilices herramientas basadas en MuPDF, como `mutool`, para convertir estos archivos.
Usa otro conversor de XPS a PDF.
:::

Cuando varias páginas impresas de OneNote hacen referencia al mismo documento XPS, Butterfly reutiliza el PDF convertido sin volver a pedirte la conversión.

## Solución de problemas

### No aparece la opción OneNote en Butterfly

Comprueba que tu versión de Butterfly permita importar desde OneNote. Se admiten archivos con las extensiones `.one` y `.onepkg`.

### OneNote no ofrece el formato `.onepkg`

Los formatos de exportación dependen de la edición de OneNote y de la configuración de la cuenta.

En ese caso, exporta cada sección como archivo `.one`. Si el bloc está en una cuenta personal de OneDrive, también puedes descargarlo desde OneNote para la Web, descomprimirlo e importar los archivos `.one` por separado.

### Butterfly solicita `xpstopdf`

El bloc contiene uno o varios documentos impresos guardados en formato XPS.

Instala `xpstopdf` y comprueba que esté disponible en `PATH`, o usa la conversión manual.

### Se rechaza el PDF convertido

Comprueba que hayas seleccionado el PDF convertido y no el XPS original ni un archivo al que solo hayas cambiado el nombre.

Cambiar la extensión de `.xps` a `.pdf` no convierte el documento.

### Falta una impresión tras la importación

Es posible que la conversión XPS haya fallado o que se haya omitido el archivo. Vuelve a importar el bloc de notas y elige el PDF convertido cuando Butterfly muestre el diálogo de conversión.

### Falta contenido o ha cambiado el formato

Es posible que el analizador de OneNote o el modelo de documento de Butterfly aún no admitan ese objeto. Conserva el bloc de notas original de OneNote y compáralo con el resultado de la importación.

## Agradecimientos

Para importar desde OneNote, Butterfly utiliza enlaces de Dart y Flutter basados en [onenote.rs](https://github.com/msiemens/onenote.rs), un analizador de código abierto para archivos de Microsoft OneNote escrito en Rust.

Agradecemos especialmente a Matthias Siemens y a quienes contribuyen a `onenote.rs` su trabajo para comprender e implementar los formatos de archivo de OneNote.
Gracias a su proyecto, Butterfly puede importar archivos de OneNote de forma nativa.

`onenote.rs` es un proyecto independiente de código abierto, sin afiliación ni respaldo oficial de Microsoft.
