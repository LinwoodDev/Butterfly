---
title: Select tool
---

Use the Select tool to choose one or more canvas elements, then move, resize, or open their [Context menu](../../context_menu). Choose **Rectangle** mode to drag a rectangular selection region or **Lasso** mode to draw around irregular content.

After selecting an element, open its properties to edit values such as position and rotation. The context menu offers clipboard, arranging, layer, collection, and export actions. If you long press an empty part of the canvas, you can paste clipboard content at that position.

## Configuración

| Propiedad                       |   Por defecto  | Descripción                                                                                                 |
| ------------------------------- | :------------: | ----------------------------------------------------------------------------------------------------------- |
| Mode                            |   Rectángulo   | Mode of selection. Valid are Rectangle and Lasso                                            |
| Hit mode                        | Touch anywhere | [Hit shapes mode](#hit-mode)                                                                                |
| Redimensionamiento proporcional |        —       | Expand this section to choose which parts of selected elements should scale proportionally. |

The **Proportional resizing** section contains two independent options:

| Opción                          | Por defecto | Descripción                                                                                                                  |
| ------------------------------- | :---------: | ---------------------------------------------------------------------------------------------------------------------------- |
| Mantener la relación de aspecto |   Apagado   | Preserve the selected elements' proportions when resizing. Hold Shift to constrain when off. |
| Anchura del trazo de escala     |   Apagado   | Scale the width of element strokes proportionally when resizing.                                             |

The lock control in the selection outline constrains movement only. It does not affect aspect-ratio preservation.

### Hit mode {#hit-mode}

Defines which part of an element needs to be touched for it to be selected.

Note that Touch edges and Touch anywhere are only relevant for [shapes](../shape)
and [polygons](../polygon).

|                                    Mode | Descripción                                                                                 |
| --------------------------------------: | :------------------------------------------------------------------------------------------ |
|                          Full Selection | The selected area needs to fully enclose the element.                       |
|         Seleccionar al tocar los bordes | The shape will be selected when the selected area intersects any edge.      |
| Seleccionar al tocar en cualquier lugar | The shape will be selected when any part of it is inside the selected area. |
