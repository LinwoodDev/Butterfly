---
title: Trazos y rellenos
---

Los ajustes de pintura determinan el aspecto de los trazos y los rellenos. Las herramientas [Lápiz](../tools/pen/), [Forma](../tools/shape/) y [Polígono](../tools/polygon/) permiten ajustar la pintura del trazo y, cuando corresponda, del relleno. Abre las propiedades de la herramienta y elige Color uniforme, Degradado, Imagen o SVG en el control de pintura.

## Color uniforme {#solid-color}

Usa un solo color en todo el trazo o relleno. Elígelo con el [selector de color](../colors/). En las herramientas que permiten cerrar una forma, el relleno inicial es de un color uniforme transparente.

| Propiedad  | Por defecto                                            | Descripción                                                                                                  |
| ---------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| Color      | Negro para los trazos y transparente para los rellenos | Color de la zona pintada.                                                                    |
| Alfa       | 255 para los trazos y 0 para los rellenos              | Opacidad desde transparente (`0`) hasta opaco (`255`). |
| Desenfoque | 0                                                      | Suaviza el borde de la zona pintada.                                                         |

## Gradiente

Mezcla los colores de las paradas del degradado con una distribución lineal o radial. Al pasar de una pintura a un degradado, la primera parada adopta el color y el valor alfa actuales. El control general **Alfa** modifica el valor alfa de todas las paradas. También puedes ajustarlas por separado.

| Propiedad        | Por defecto                                                            | Descripción                                                                                                                             |
| ---------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Paradas de color | Negro en `0` y blanco en `1`                                           | Cada parada tiene una posición, un color y un valor alfa. La posición determina dónde aparece el color. |
| Alfa             | 255 para un trazo opaco nuevo y 0 al convertir un relleno transparente | Cambia la opacidad de todas las paradas de `0` a `255`.                                                                 |
| Desenfoque       | `0`                                                                    | Suaviza el borde pintado.                                                                                               |

### Degradado lineal

Las posiciones inicial y final definen el eje del degradado. Las coordenadas son relativas al elemento pintado. `(0, 0)` es la esquina superior izquierda y `(1, 1)` la inferior derecha.

| Propiedad | Por defecto | Descripción                                   |
| --------- | ----------- | --------------------------------------------- |
| Comenzar  | `(0, 0)`    | Inicio del eje del degradado. |
| Fin       | `(1, 0)`    | Final del eje del degradado.  |

### Degradado radial

Un degradado radial se extiende desde un punto interior hacia un círculo exterior. Las posiciones son relativas al elemento pintado y los radios a la mitad de la diagonal de su cuadro delimitador.

| Propiedad   | Por defecto                   | Descripción                                                                                     |
| ----------- | ----------------------------- | ----------------------------------------------------------------------------------------------- |
| Centrar     | `(0.5, 0.5)`                  | Centro del círculo exterior respecto a los límites del elemento.                |
| Radius      | `0.5`                         | Radio del círculo exterior.                                                     |
| Punto focal | Desactivado, se usa el centro | Activa esta opción para desplazar el punto de inicio interior fuera del centro. |
| Radio focal | `0`                           | Radio del círculo interior cuando el punto focal está activo.                   |

## Imágenes y SVG como fuente de pintura

Usa una imagen de mapa de bits o un SVG importado como fuente de pintura. Elige **Imagen** o **SVG** y pulsa **Importar** en los controles de pintura para seleccionar un archivo. La fuente se guarda con el documento.

| Propiedad  | Por defecto | Descripción                                                                                                          |
| ---------- | ----------- | -------------------------------------------------------------------------------------------------------------------- |
| Fuente     | Ninguna     | Imagen o SVG para la zona pintada.                                                                   |
| Tinte      | Blanco      | Filtro de color. El blanco con el valor alfa máximo conserva los colores originales. |
| Alfa       | 255         | Opacidad de la fuente teñida, de `0` a `255`.                                                        |
| Escala     | `0.25`      | Tamaño del patrón de origen en la zona pintada.                                                      |
| Desenfoque | `0`         | Suaviza el borde pintado.                                                                            |

Para colocar una imagen o un SVG como elemento independiente del lienzo, consulta [Importación](../importing/). Para cubrir un área rectangular con líneas o puntos, usa la [herramienta Textura](../tools/texture/). Los patrones de página completa se configuran en [Fondo](../background/).
