---
title: Select tool
---

Use the Select tool to choose one or more canvas elements, then move, resize, or open their [Context menu](../../context_menu). Choose **Rectangle** mode to drag a rectangular selection region or **Lasso** mode to draw around irregular content.

After selecting an element, open its properties to edit values such as position and rotation. The context menu offers clipboard, arranging, layer, collection, and export actions. If you long press an empty part of the canvas, you can paste clipboard content at that position.

## Konfigurace

| Majetek                   |     Výchozí    | L 343, 22.12.2009, s. 1).                   |
| ------------------------- | :------------: | ----------------------------------------------------------------------------------------------------------- |
| Mode                      |    Obdélník    | Mode of selection. Valid are Rectangle and Lasso                                            |
| Hit mode                  | Touch anywhere | [Hit shapes mode](#hit-mode)                                                                                |
| Přiměřená změna velikosti |        —       | Expand this section to choose which parts of selected elements should scale proportionally. |

The **Proportional resizing** section contains two independent options:

| Možnost              | Výchozí | Popis                                                                                                                        |
| -------------------- | :-----: | ---------------------------------------------------------------------------------------------------------------------------- |
| Zachovat poměr stran | Vypnuto | Preserve the selected elements' proportions when resizing. Hold Shift to constrain when off. |
| Škálování čáry       | Vypnuto | Scale the width of element strokes proportionally when resizing.                                             |

The lock control in the selection outline constrains movement only. It does not affect aspect-ratio preservation.

### Hit mode {#hit-mode}

Defines which part of an element needs to be touched for it to be selected.

Note that Touch edges and Touch anywhere are only relevant for [shapes](../shape)
and [polygons](../polygon).

|                               Mode | Popis                                                                                       |
| ---------------------------------: | :------------------------------------------------------------------------------------------ |
|                     Full Selection | The selected area needs to fully enclose the element.                       |
|            Vybrat při dotyku hrany | The shape will be selected when the selected area intersects any edge.      |
| Vyberte, když se dotknete kdekoliv | The shape will be selected when any part of it is inside the selected area. |
