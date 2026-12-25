---
title: Almacenamiento
sidebar_position: 2
---

Butterfly ofrece varias formas de guardar tus notas.
Puedes guardarlas en tu dispositivo o en la nube (WebDAV).

## Directorio de datos {#data-directory}

El directorio de datos contiene los documentos, las plantillas y los paquetes.
En el ordenador se encuentra en `
/Documents/Linwood/Butterfly`.
En móvil está en `getExternalFilesDir(null)/Linwood/Butterfly`.
También puedes cambiarlo en [Ajustes → Datos](../settings/#data-and-connections).

En este directorio encontrarás una carpeta `Documents`, `Templates` y `Packs`.

Al cambiar **Ajustes → Datos → Directorio de datos**, los datos existentes de la aplicación se trasladan al nuevo directorio. Para explorar otras carpetas sin cambiar este directorio, añade conexiones locales.

## Conexiones locales {#local}

En la aplicación nativa, abre **Ajustes → Conexiones → Añadir conexión → Local**.
Elige un nombre y un directorio base y selecciona **Crear**. Añade una conexión por cada ubicación de almacenamiento que quieras explorar. Usa **Fuentes** en la vista de archivos para alternar entre el almacenamiento predeterminado y tus conexiones. También puedes elegir una conexión predeterminada en los ajustes.

Por defecto, una conexión con el directorio base `/mnt/data/notes` guarda las notas en `/mnt/data/notes/Documents`, las plantillas en `/mnt/data/notes/Templates` y los paquetes en `/mnt/data/notes/Packs`. Abre **Avanzado** para cambiar estos directorios:

| Directorio de documentos                              | Dónde se guardan las notas                           |
| ----------------------------------------------------- | ---------------------------------------------------- |
| Vacío                                                 | Directorio Documentos desactivado para esta conexión |
| `Documents` (Valor predeterminado) | `/mnt/data/notes/Documents`                          |
| `myfolder`                                            | `/mnt/data/notes/myfolder`                           |
| `.`                                                   | Directamente en `/mnt/data/notes`                    |
| `/mnt/other/notes` (ruta absoluta) | `/mnt/other/notes`                                   |

Se aplican las mismas reglas a los campos de los directorios de plantillas y paquetes. Si dejas el campo vacío, se desactiva ese tipo de directorio para la conexión sin crear una carpeta de sustitución. Usa `.` para guardar los archivos directamente en la carpeta base.
Si dejas vacío el directorio base, la ruta de cada directorio habilitado debe ser absoluta.
Al elegir un directorio, se permite el acceso a esa carpeta sin importar ni mover los archivos que contiene. Las conexiones existentes conservan la estructura de directorios configurada.

Las rutas **de la vista de archivos** son relativas al directorio Documentos de la fuente seleccionada. Por ejemplo, `/myfolder/note.bfly` en una conexión cuyo directorio Documentos es `/mnt/data/notes` corresponde a `/mnt/data/notes/myfolder/note.bfly` en el disco.
No introduzcas la ruta completa del dispositivo en la vista de archivos ni en el directorio de notas de una plantilla.
Introduce las rutas del dispositivo en los ajustes de directorios de la conexión.

### Abrir y eliminar conexiones

En una nota abierta desde una conexión, `@connection_name` aparece después de la ruta para identificar la fuente. Una nota `.bfly` o `.tbfly` abierta desde el gestor de archivos del dispositivo usa su ruta en el dispositivo y se guarda en el mismo archivo. No necesita un nombre de conexión. Si importas otros formatos, al guardar se crea una nueva nota de Butterfly.

Al eliminar una conexión, solo se borra su configuración de Butterfly. No se borran ni se mueven las notas, plantillas o paquetes de los directorios conectados. Vuelve a añadir la conexión para explorarlos. Si eliminas la conexión de un documento abierto, ya no podrás guardarlo en ella. Vuelve a conectarte o exporta la nota a otra carpeta.

## Web {#web}

Los datos de la aplicación se almacenan en su navegador. Se almacena en un almacenamiento local.
Abre las herramientas del desarrollador en tu navegador y verás los datos.

## Plataformas nativas

De forma predeterminada, la aplicación guarda los datos en la subcarpeta «Linwood/Butterfly» de Documentos. La carpeta se crea al guardar datos por primera vez. Esta carpeta se puede cambiar en la configuración.

## Almacenamiento remoto {#remote}

:::note

Esta característica no está disponible en la web.

:::

Puedes guardar los datos de la aplicación en un servidor remoto. Esto es útil si desea compartir los datos con otras personas o si tiene varios equipos. Actualmente sólo el protocolo `WebDAV` es compatible.

Para añadir un servidor remoto, abre [Ajustes → Conexiones](../settings/#data-and-connections) y añade una conexión.
Añadir la URL del servidor remoto y el nombre de usuario y contraseña. Después, puede especificar la carpeta donde se almacenan los datos.

Consulta la documentación para obtener la URL de WebDAV.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (ejemplo: `https://nextcloud.example.com/remote.php/dav/files/username/`, sustituyendo `username` y `nextcloud.example.com` por los valores correctos)

### Instrucciones para Nextcloud

#### Cómo obtener la URL

1. Abre `Archivos`.
  ![](@assets/img/webDAV/URLstep1.png)
2. Pulsa `Ajustes de archivos` al pie de la barra lateral.
  ![](@assets/img/webDAV/URLstep2.png)
3. Desplázate hasta la sección `WebDAV` y copia la URL completa.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Vuelve a Butterfly y pega la dirección en el campo URL.
  ![](@assets/img/webDAV/URLstep5.png)

#### Cómo obtener la contraseña y el nombre de usuario

1. Pulsa tu foto de perfil en la esquina para acceder a tu cuenta de Nextcloud.
2. Pulsa `Ajustes`.
  ![](@assets/img/webDAV/Name1.png)
3. En la pestaña Seguridad, baja hasta `Dispositivos y sesiones`.
4. Escribe el nombre que quieras en el campo del nombre de la aplicación.
   - Un nombre como «Conexión Butterfly» facilita su identificación.
5. Pulsa `Crear nueva contraseña de aplicación`.
  ![](@assets/img/webDAV/Name2.png)
6. Tras autenticarte, copia el nombre de usuario asociado a la contraseña de aplicación y pégalo en el campo Nombre de usuario de Butterfly.
  ![](@assets/img/webDAV/Name3.png)
7. Por último, copia la contraseña y pégala en el campo Contraseña de Butterfly.
  ![](@assets/img/webDAV/Name4.png)

#### Finalizar la configuración de la conexión

A continuación, pulsa `Conectar`.

Si la conexión funciona, aparecerán nuevos campos al final del cuadro de diálogo.
![Aparecen dos campos nuevos al final del cuadro de diálogo](@assets/img/webDAV/Directory1.jpg)

En el campo `Nombre`, escribe el nombre que quieras para esta conexión.

En `Directorio`, indica dónde debe guardar Butterfly los archivos en la nube.

Si escribes `ButterflyDocs` en `Directorio`, Butterfly guardará todos los archivos en la carpeta `ButterflyDocs` de la nube.

:::note

- Por precaución, evita los símbolos en los nombres de las carpetas.
- Si la carpeta no existe, Butterfly la creará.
:::

Tras indicar la carpeta donde Butterfly debe guardar las notas, pulsa `Crear`.

Ya está todo listo. La sincronización con la nube ya debería funcionar. 🎉

### Sincronización sin conexión {#offline}

Esta función le permite editar sus archivos en servidores remotos mientras esté fuera de línea.
Abre el menú emergente en un archivo o carpeta y haz clic en `Sync`. Esto descargará el archivo o carpeta y lo guardará localmente. Para sincronizar todo el directorio raíz, haga clic en la marca de verificación en el diálogo de crear o haga clic en el control remoto en la configuración y haga clic en la marca de verificación en la sección de administración.

Hay algunas limitaciones:

- No puede eliminar un archivo o carpeta mientras esté desconectado.
- No puede añadir, editar o eliminar plantillas mientras esté desconectado.

## Otros métodos de almacenamiento

Si estás en un dispositivo nativo, también puedes sincronizar el directorio de aplicaciones con tu plataforma favorita.
Google Drive tiene una [aplicación oficial](https://www.google.com/drive/download/) para Windows y hay aplicaciones no oficiales en Play Store.
En Linux también puedes usar el almacenamiento remoto del sistema y cambiar el directorio de datos a esa ubicación, o añadir almacenamiento externo con el botón Añadir conexión.

## Tipos de archivo compatibles {#supported-file-types}

Butterfly permite importar archivos SVG, notas de Butterfly (.bfly) y notas de Butterfly sin empaquetar (.tbfly).

Para añadir archivos a un documento o generar archivos de salida, consulta [Importar](../importing/) y [Exportar](../exporting/).

### Nota de Butterfly (.bfly)

Este es el formato recomendado para guardar notas.

Es un archivo ZIP con los datos de la nota, principalmente en archivos JSON.
Estos archivos JSON en bruto no están diseñados para la lectura humana.

### Nota de Butterfly sin empaquetar (.tbfly)

Este formato se recomienda para sistemas de control de versiones como Git.

Este archivo **no** es un archivo ZIP. Está en formato _JSON_.
Contiene toda la información de la nota en un único archivo JSON con formato de fácil lectura. Tarda más en cargarse que una nota de Butterfly normal.

### SVG

¡Este tipo de archivo no guarda información sobre la nota!
Al importarlo, Butterfly trata este archivo como una sola imagen.

Usa este formato _SOLO_ si la nota no debe modificarse en Butterfly.
