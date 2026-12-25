---
title: Ajustes
---

Abre **Ajustes** desde el engranaje de la pantalla de inicio o desde el menú de Butterfly en un documento. Usa el campo de búsqueda para localizar un ajuste por su nombre. Muchas páginas de ajustes permiten restablecer los valores predeterminados de la sección.

## General y personalización

**General** muestra la versión actual y enlaces a las notas de la versión, la ayuda, el código fuente y la información del proyecto. **Personalización** controla el tema, el diseño, el idioma, la densidad de la interfaz, el alto contraste y, cuando está disponible, la barra de título nativa.

Usa **Copiar información del sistema** para copiar la versión de Butterfly, los datos disponibles del dispositivo y del sistema operativo y la RAM detectada. Con **Reportar un error** puedes revisar estos datos y elegir si los incluyes en el formulario de GitHub. El campo **Relevant log output** contiene datos del sistema, el error actual y la traza de pila si están disponibles, y hasta tres advertencias o errores de los últimos cinco minutos. Las entradas largas se acortan. Elimina los datos privados de la vista previa antes de abrir GitHub. El enlace envía los datos incluidos a Linwood y GitHub.

## Comportamientos

Elige si Butterfly guarda automáticamente, espera un tiempo antes de guardar, mantiene visible el botón Guardar o requiere guardar a mano. Si eliges el guardado automático con retardo, configura aquí también el tiempo de espera. También puedes elegir qué se abre al iniciar y si la aplicación se inicia a pantalla completa.

La página **Estados del documento** de Comportamientos controla qué ajustes del editor recuerda Butterfly entre sesiones. Puede recordar la página actual, la posición de la cámara, los bloqueos, la herramienta seleccionada y el estado del navegador, las capas y las áreas. Estas preferencias de vista y edición se guardan por separado del contenido del documento.

El **encuadre automático de miniaturas** determina qué parte de la última página activa captura la opción **Actualizar miniatura al cerrar**. La opción predeterminada, **Contenido completo de la página**, ajusta todo el contenido visible al tamaño de la miniatura. Elige **Última vista** para capturar la vista que dejaste en pantalla. Los documentos nuevos tienen activada la actualización automática. Capturar una miniatura a mano la desactiva para ese documento.

Las **opciones de colaboración** definen el comportamiento inicial de la barra de herramientas, la página, el área, los cursores y las vistas previas en directo en las nuevas [sesiones de colaboración](../collaboration/#collaboration-options).

Otros ajustes de comportamiento controlan la navegación por el lienzo, el renderizado y la colocación del material importado. Por ejemplo, **Distribuir en páginas** afecta a las importaciones paginadas y **Escala de imagen** cambia el tamaño de las imágenes importadas.

### Tamaño caché de imagen

En **Ajustes → Comportamientos → Tamaño de la caché de imágenes** puedes limitar la memoria que Butterfly dedica a guardar imágenes en caché **por cada documento abierto**. Una caché mayor puede mejorar la fluidez al desplazarte por notas con muchas imágenes.

Por defecto, el modo **Automático** elige el límite según la memoria RAM que indica el dispositivo. Ese valor puede ser algo inferior a la capacidad anunciada.

| RAM habitual del dispositivo | RAM detectada           | Límite automático por documento |
| ---------------------------- | ----------------------- | ------------------------------: |
| 4 GB o menos                 | Menos de 5 GiB          |                         128 MiB |
| 6 GB                         | De 5 a menos de 7 GiB   |                         192 MiB |
| 8 GB                         | De 7 a menos de 10 GiB  |                         256 MiB |
| 12 GB                        | De 10 a menos de 14 GiB |                         384 MiB |
| 16 GB o más                  | 14 GiB o más            |                         512 MiB |

Si Butterfly no puede detectar la RAM del dispositivo, usa 128 MiB.

Para fijar tu propio límite, arrastra el control deslizante o introduce un valor exacto en MiB. **Rango extendido** permite arrastrar el control a valores más altos sin modificar la selección actual al activarlo. Elige **Automático** para restablecer el límite recomendado y pulsa **Guardar**.

## Dispositivos de entrada y vista {#inputs-and-view}

**Dispositivos de entrada** tiene páginas independientes para el ratón, la pantalla táctil, el teclado y el lápiz óptico. Asigna acciones para activar herramientas y trabajar con el documento, ajusta la sensibilidad y comprueba los eventos de entrada con la prueba de puntero. Para más detalles, consulta [Atajos](../shortcuts/) y [Compatibilidad con lápices ópticos](../stylus-support/).

**Ver** permite ajustar los controles de zoom, el panel de propiedades, la posición y el tamaño de la barra de herramientas, la barra de navegación y las vistas previas del navegador. La sección Inicio controla las miniaturas y la visibilidad de las extensiones de archivo. Estos ajustes afectan a todos los documentos. La [pestaña Cámara de Utilidades](../utilities/#camera) cambia la vista del documento actual.

Para los **controles de cámara** puedes elegir **Temporal en móvil** (predeterminado), **Oculto**, **Temporal** o **Siempre**. Los controles temporales aparecen al hacer zoom o girar y se desvanecen tras cinco segundos de inactividad. Permanecen visibles mientras los usas o editas un valor. La opción Temporal en móvil mantiene los controles siempre visibles en pantallas grandes. Elige por separado la posición, la distribución y la visualización del giro en Ver.

## Datos y conexiones {#data-and-connections}

**Datos** incluye las copias de seguridad, el directorio de datos, la gestión de plantillas y paquetes, la exportación de archivos y las opciones para importar, exportar o restablecer los ajustes. Antes de cambiar el directorio de datos, consulta [Almacenamiento](../storage/#data-directory) para saber dónde guarda Butterfly los documentos y los recursos reutilizables.

**Conexiones** permite gestionar el almacenamiento externo en las plataformas nativas compatibles. Añade una conexión, elige la predeterminada o abre una para gestionarla. Consulta [Almacenamiento remoto](../storage/#remote) para configurar WebDAV y conocer la sincronización sin conexión. Las conexiones no están disponibles en la aplicación web.

## Experimentos y registros

**Experimentos** incluye funciones opcionales que pueden cambiar, como la [colaboración](../collaboration/). **Registros** ofrece información de diagnóstico para investigar problemas o comunicar errores.
