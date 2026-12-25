---
title: Atajos
---

Los atajos asocian una entrada a una acción del editor.

## Configurar atajos {#configure}

Abre `Ajustes` → `Entradas` y elige el método que quieras configurar, como `Ratón`, `Táctil`, `Teclado` o `Lápiz digital`. La lista muestra las entradas configurables y las acciones asignadas.

Las acciones se dividen en [activadores de herramientas](#tool-activators) y [acciones del documento](#document-actions).

**Nota:** Si asignas un atajo a un toque doble o triple, Butterfly retiene temporalmente las entradas normales del botón del ratón, de la pantalla táctil o del lápiz óptico correspondiente. Un toque breve y único se procesa 500 ms después de soltar. Si te desplazas más de 18 píxeles lógicos desde el punto inicial, la entrada se procesa de inmediato para que puedas dibujar sin esperar. Para eliminar esta espera, selecciona `Ninguno` en ambos atajos de esa entrada. Los atajos que se activan al mantener una tecla pulsada o al tocar con dos o tres dedos no generan esta espera.

## Activadores de herramientas {#tool-activators}

Personaliza los controles cambiando las herramientas asignadas a cada entrada.

**Nota:** Los activadores se ignoran mientras usas ciertas herramientas, como Seleccionar, Etiqueta y Área.

- `Ninguno` no ejecuta ninguna acción.
- `Herramienta activa` usa la herramienta seleccionada en la barra de herramientas.
- `Mano` activa la mano como [herramienta temporal](../tools#temporary-tools) para desplazar el lienzo.
- `Preajustes`: elige un ajuste de herramienta de un paquete integrado o de usuario para usarlo como [herramienta temporal](../tools#temporary-tools), independientemente de la barra de herramientas. Las etiquetas de los atajos muestran el nombre de la herramienta seguido del nombre del paquete. Los ajustes solo guardan la ruta del paquete y del preajuste, por lo que las actualizaciones del preajuste también se aplican a la entrada.
- `Herramienta de la barra` activa como [herramienta temporal](../tools#temporary-tools) la situada en la posición indicada. Las posiciones se cuentan desde la izquierda. La posición `1` corresponde a la primera herramienta de la izquierda. La captura siguiente muestra cómo se numeran las posiciones. Para reordenar las herramientas, consulta [Personalizar la barra de herramientas](../intro/#customizing-the-toolbar).

![barra de herramientas numerada](toolbar_numbered.png)

## Acciones del documento {#document-actions}

- `Ninguno` no ejecuta ninguna acción.
- `Pulsación larga` abre el [menú contextual](../context_menu).
- `Buscar` busca páginas y herramientas en el documento.
- `Deshacer` activa la [herramienta Deshacer](../tools/undo).
- `Rehacer` activa la [herramienta Rehacer](../tools/redo).
- `Fondo` abre el [cuadro de diálogo Fondo](../background).
- `Guardar` guarda el estado del documento.
- `Cambiar ruta` cambia la ubicación del documento respecto a la carpeta `Documents` del [directorio de datos](../storage/#data-directory).
- `Acercar` amplía el lienzo en la posición actual. Consulta [Cámara](../utilities/#camera).
- `Alejar` reduce el lienzo en la posición actual. Consulta [Cámara](../utilities/#camera).
- `Girar a la izquierda` gira el lienzo en sentido antihorario. Consulta [Cámara](../utilities/#camera).
- `Girar a la derecha` gira el lienzo en sentido horario. Consulta [Cámara](../utilities/#camera).
- `Pantalla completa` activa o desactiva la [pantalla completa](../tools/full_screen).
- `Ocultar interfaz` deja visible solo el lienzo. Para salir de esta vista, pulsa `Salir` abajo a la derecha.
- `Página siguiente` abre la [página](../pages) siguiente.
- `Página anterior` abre la [página](../pages) anterior.
- `Seleccionar todo` selecciona todos los elementos del lienzo.
- `Pegar` inserta el contenido del portapapeles.
- `Herramienta 1–10` activa la herramienta de la posición indicada en la barra.

Ajusta los pasos de giro y zoom del lienzo en `Ajustes` → `Comportamiento`.

---

## Ratón

### Configuración del ratón

|                 Propiedad | Por defecto | Descripción                                                                             |
| ------------------------: | :---------: | :-------------------------------------------------------------------------------------- |
| Ocultar cursor al dibujar |     true    | Oculta el puntero del ratón mientras dibujas para que no tape el trazo. |

### Atajos del ratón

**Activadores de herramientas**:

- `Izquierdo`: mantener pulsado el botón izquierdo. Por defecto, `Herramienta activa`.
- `Central`: mantener pulsada la rueda del ratón. Por defecto, `Mano`.
- `Derecho`: mantener pulsado el botón derecho. Por defecto, `Posición 2 de la barra de herramientas`.
- `Atrás`: clic en el cuarto botón lateral de algunos ratones.
- `Adelante`: clic en el quinto botón lateral de algunos ratones.

**Acciones del documento**:

_Todas las acciones de documento del ratón están configuradas en `Ninguna` por defecto._

- `Doble clic izquierdo`: doble clic en el botón izquierdo.
- `Triple clic izquierdo`: triple clic en el botón izquierdo.
- `Doble clic central`: doble clic en la rueda.
- `Triple clic central`: triple clic en la rueda.
- `Doble clic derecho`: doble clic en el botón derecho.
- `Triple clic derecho`: triple clic en el botón derecho.
- `Doble clic de retroceso`: doble clic en el cuarto botón del ratón, situado en el lateral.
- `Triple clic de retroceso`: triple clic en el cuarto botón del ratón, situado en el lateral.
- `Doble clic de avance`: doble clic en el quinto botón del ratón, situado en el lateral.
- `Triple clic de avance`: triple clic en el quinto botón del ratón, situado en el lateral.

## Pulsar

### Configuración táctil

|         Propiedad | Por defecto | Descripción                                                                                                                                  |
| ----------------: | :---------: | :------------------------------------------------------------------------------------------------------------------------------------------- |
| Gestos de entrada |     true    | Permite desplazar y ampliar o reducir el lienzo mediante gestos táctiles incluso con una herramienta de dibujo seleccionada. |
|    Mover en gesto |     true    | Permite que los gestos multitáctiles muevan el lienzo en lugar de interactuar con el contenido de las notas.                 |

### Atajos táctiles

**Activadores de herramientas**:

- `Tocar`: tocar la pantalla. Por defecto, `Herramienta activa`.

**Acciones del documento**:

_Todas las acciones táctiles del documento están configuradas en `Ninguna` por defecto._

- `Doble pulsación`: tocar dos veces.
- `Triple pulsación`: tocar tres veces.
- `Toque con dos dedos`: tocar la pantalla con dos dedos a la vez.
- `Toque con tres dedos`: tocar la pantalla con tres dedos a la vez.

## Teclado {#keyboard}

En **Ajustes → Entradas → Teclado**, usa **Atajos de pulsación mantenida** para activar herramientas, **General** y **Proyecto** para las acciones del documento y **Etiqueta** para el [formato de las etiquetas](#editing-a-label).

Selecciona una acción y pulsa la nueva combinación de teclas. Si otra acción ya usa esa combinación, cambia primero su atajo. Usa el botón de restablecimiento para recuperar el atajo predeterminado.
Si tras una actualización un nuevo atajo predeterminado entra en conflicto con uno personalizado guardado, el personalizado sigue funcionando. Los ajustes del teclado muestran las dos acciones en conflicto.

### Atajos al mantener pulsado

_No hay una configuración predeterminada. Puedes asignar las teclas que quieras a los **activadores de herramientas**._

### General

- `Ctrl` + `N`: Nuevo archivo
- `Ctrl` + `Shift` + `N`: Nuevo archivo de plantilla
- `Ctrl` + `Shift` + `S`: Exportar
- `Ctrl` + `Shift` + `E`: Exportar como texto
- `Ctrl` + `Alt` + `Shift` + `E`: Exportar como imagen
- `Ctrl` + `Shift` + `P`: Exportar como PDF
- `Ctrl` + `Alt` + `E`: Exportar como SVG
- `Ctrl` + `Alt` + `P`: Abrir paquetes
- `Ctrl` + `Alt` + `S`: Abrir ajustes
- `Escape`: Escapar

### Projekt

- `Ctrl` + `K`: Abrir la búsqueda
- `Ctrl` + `Z`: Deshacer
- `Ctrl` + `Y`: Rehacer
- `Ctrl` + `Mayús` + `B`: abrir el cuadro de diálogo del fondo
- `Ctrl` + `S`: Guarda
- `Alt` + `S`: Cambia la ruta
- `Ctrl` + `+`: Acercar
- `Ctrl` + `-`: Alejar
- `Ctrl` + `Shift` + `Left`: Girar izquierda
- `Ctrl` + `Shift` + `Right`: Rotar derecha
- Mantén pulsadas `Mayús` + `Espacio` y arrastra el ratón o el lápiz óptico para girar en torno al centro del lienzo (configurable en Ajustes → Entradas → Teclado → Proyecto).
- `F11`: Pantalla completa
- `F12`: Ocultar IU
- `Arrow Right`: Siguiente diapositiva
- `Arrow Left`: Diapositiva anterior
- `Page Down`: Página siguiente
- `Page Up`: Página anterior
- `Ctrl` + `Space`: Pausar presentación
- `Ctrl` + `A`: Seleccionar todo
- `Ctrl` + `V`: Pegar
- `Ctrl` + (`1` - `0`): Cambia a herramienta

### Editar una etiqueta

Estos atajos funcionan mientras editas una etiqueta. En macOS e iOS, también puedes usar `Comando` en lugar de `Ctrl` para los atajos predeterminados de las etiquetas.

| Atajo                  | Texto enriquecido      | Markdown        |
| ---------------------- | ---------------------- | --------------- |
| `Ctrl` + `B`           | Negrita                | Negrita         |
| `Ctrl` + `I`           | Cursiva                | Cursiva         |
| `Ctrl` + `U`           | Bajo línea             | —               |
| `Ctrl` + `Mayús` + `X` | Tachado                | Tachado         |
| `Ctrl` + acento grave  | —                      | Código en línea |
| `Ctrl` + `L`           | Alinear a la izquierda | —               |
| `Ctrl` + `E`           | Centrar                | —               |
| `Ctrl` + `R`           | Alinear a la derecha   | —               |
| `Ctrl` + `J`           | Justificar             | —               |

Selecciona texto para darle formato o usa un atajo antes de escribir. En Markdown, el atajo rodea la selección con marcadores o coloca el cursor entre ellos.

## Lápiz óptico

### Configuración del lápiz digital

|                                  Propiedad |                     Valores                    | Descripción                                                                                                                     |
| -----------------------------------------: | :--------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------ |
|                          Solo lápiz óptico | Automático, Siempre encendido, Siempre apagado | Al permitir dibujar solo con el lápiz digital, evita las marcas accidentales de la mano o el ratón.             |
| Mostrar el interruptor «Solo lápiz óptico» |                   true, false                  | Muestra un interruptor rápido sólo para el uso en el editor después de que Butterfly detecte un estilo.         |
|               Ignorar la presión del lápiz |             Nunca, Primero, Siempre            | Controla si la presión del lápiz digital cambia el trazo y compensa las lecturas imprecisas de algunos lápices. |

### Atajos del lápiz digital

El lápiz digital usa los siguientes **activadores de herramientas** de forma predeterminada.

- `Lápiz digital`: uso normal del lápiz. Por defecto, `Herramienta activa`.
- `Lápiz invertido`: uso del extremo opuesto del lápiz. Usa por defecto el preajuste integrado del borrador de trazos (se conservan las asignaciones guardadas).
- `Primero`: mantén pulsado el botón principal si está disponible. Por defecto, `Posición 3 de la barra de herramientas` (normalmente el borrador de trazos).
- `Segundo`: mantén pulsado el botón secundario si está disponible. Por defecto, `Posición 2 de la barra de herramientas`.

_Todas las **acciones del documento** del lápiz están configuradas en `Ninguna` por defecto._

- `Doble toque con lápiz`: toca dos veces con el lápiz.
- `Triple toque con lápiz`: toca tres veces con el lápiz.
- `Doble toque con lápiz invertido`: toca dos veces con el lápiz invertido.
- `Triple toque con lápiz invertido`: toca tres veces con el lápiz invertido.
- `Doble toque, primer botón`: toca dos veces con el lápiz mientras mantienes pulsado el botón principal.
- `Triple toque, primer botón`: toca tres veces con el lápiz mientras mantienes pulsado el botón principal.
- `Doble toque, segundo botón`: toca dos veces con el lápiz mientras mantienes pulsado el botón secundario.
- `Triple toque, segundo botón`: toca tres veces con el lápiz mientras mantienes pulsado el botón secundario.
