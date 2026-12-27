---
title: Select tool
---


Use the Select tool to choose one or more canvas elements, then move, resize, or open their [Context menu](../../context_menu). Choose **Rectangle** mode to drag a rectangular selection region or **Lasso** mode to draw around irregular content.

After selecting an element, open its properties to edit values such as position and rotation. The context menu offers clipboard, arranging, layer, collection, and export actions. If you long press an empty part of the canvas, you can paste clipboard content at that position.

## Recognize handwriting

Select handwritten pen strokes and choose **Recognize text** from the context menu.
Choose an installed [handwriting model](/docs/v2/handwriting/#choose-a-model) and check the preview.
For overlapping lines or columns, select one line at a time.

Edit the result before copying it or inserting it below the selection.
Enable **Replace original** to replace the selected strokes in one undoable step.
Other selected elements stay untouched. To convert new strokes as you write,
enable [automatic conversion on a pen](../pen/#convert-handwriting-to-text).

## Configuration

| Property              |    Default     | Description                                                                                         |
|-----------------------|:--------------:|-----------------------------------------------------------------------------------------------------|
| Mode                  |   Rectangle    | Mode of selection. Valid are Rectangle and Lasso                                                    |
| Hit mode              | Touch anywhere | [Hit shapes mode](#hit-mode)                                                                        |
| Proportional resizing |       —        | Expand this section to choose which parts of selected elements should scale proportionally.          |

The **Proportional resizing** section contains two independent options:

| Option               | Default | Description                                                                                     |
|----------------------|:-------:|-------------------------------------------------------------------------------------------------|
| Keep aspect ratio    |   Off   | Preserve the selected elements' proportions when resizing. Hold Shift to constrain when off.   |
| Scale stroke widths  |   Off   | Scale the width of element strokes proportionally when resizing.                               |

The lock control in the selection outline constrains movement only. It does not affect aspect-ratio preservation.

### Hit mode {#hit-mode}

Defines which part of an element needs to be touched for it to be selected.

Note that Touch edges and Touch anywhere are only relevant for [shapes](../shape)
and [polygons](../polygon).

|                          Mode | Description                                                                 |
|------------------------------:|:----------------------------------------------------------------------------|
|                Full Selection | The selected area needs to fully enclose the element.                       |
|    Select when touching edges | The shape will be selected when the selected area intersects any edge.      |
| Select when touching anywhere | The shape will be selected when any part of it is inside the selected area. |
