---
title: Herramienta Tabla
---

Usa la herramienta Tabla para añadir una cuadrícula de celdas al lienzo. Añádela desde **Añadir → Superficie**, selecciónala y toca o haz clic en un punto vacío para crear una tabla. La tabla predeterminada tiene tres filas y tres columnas. Su tamaño inicial depende del número de filas y columnas, salvo que fijes la anchura o la altura en las propiedades de la herramienta.

## Configurar la herramienta

Vuelve a seleccionar la herramienta Tabla para abrir sus propiedades. Puedes ajustar el número de filas y columnas, la anchura y la altura, el color del borde, el grosor y el estilo del trazo, el color de relleno y si el aspecto depende del zoom. Usa el [selector de color](../../colors/) para los bordes y el relleno. Estos ajustes se aplican a las tablas que crees con esa herramienta.

## Editar una tabla existente

- Selecciona una celda con la herramienta Tabla. Arrastra sobre varias celdas para seleccionar un intervalo.
- El menú contextual de la celda permite insertar una fila encima o debajo, una columna antes o después o eliminar la fila o la columna de la celda. La tabla debe conservar al menos una fila y una columna.
- Abre **Propiedades** en el menú contextual para cambiar el relleno, los bordes, la altura de fila o la anchura de columna de la celda seleccionada. Los cambios de altura o anchura afectan a toda la fila o columna correspondiente.
- Selecciona una línea del borde para editarla entera. Vuelve a seleccionar la misma línea para editar un solo segmento. Abre **Propiedades** para cambiar su color, grosor o estilo de trazo.
- Arrastra un borde interior para ajustar el tamaño de las filas o columnas contiguas.

Para cambiar toda la tabla, selecciónala y usa sus propiedades para modificar el número de filas y columnas, el borde y el relleno. Usa la [herramienta de selección](../select/) para mover la tabla u ordenarla respecto a otros elementos del lienzo.

La herramienta Tabla crea una cuadrícula visual. No permite fórmulas de hoja de cálculo ni editar texto dentro de las celdas. Añade [etiquetas](../label/) aparte para colocar texto sobre la tabla.

## Configuración

Estos ajustes se aplican a las tablas nuevas. Selecciona una tabla existente para editar sus propiedades.

| Propiedad           | Por defecto                     | Descripción                                                                                                                                                                    |
| ------------------- | ------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Filas               | 3                               | Número inicial de filas.                                                                                                                                       |
| Columnas            | 3                               | Número inicial de columnas.                                                                                                                                    |
| Ancho               | 0                               | Anchura fija de la tabla. El valor `0` calcula la anchura predeterminada según las columnas.                                                   |
| Altura              | 0                               | Altura fija de la tabla. El valor `0` calcula la altura predeterminada según las filas.                                                        |
| Borde               | Negro, línea continua, grosor 1 | Color, grosor y estilo de trazo de los bordes. En los estilos discontinuos también se puede ajustar la longitud de los guiones y los espacios. |
| Rellenar            | Transparente                    | Color de fondo y valor alfa de la tabla.                                                                                                                       |
| Dependiente de zoom | Apagado                         | Ajusta el tamaño inicial de la tabla según el nivel de zoom.                                                                                                   |
