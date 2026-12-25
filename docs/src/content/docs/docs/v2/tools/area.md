---
title: Area tool
---

The area tool allows you to create, edit and remove areas.

For an overview of how areas work, see [Areas](../../areas).

## Actions

| Mouse | Touch | Action |
|:------|:------|:-------|
| Drag from empty space | Drag from empty space | Create a new area |
| Drag inside an area | Drag inside an area | Move the area and its contents |
| Click an area | Tap an area | Show resize handles |
| Drag a handle | Drag a handle | Resize the area |
| Middle click and drag | Two fingers | Move the canvas |
| **Ctrl** + drag | Long-press and drag | Create an area inside another area |
| Right click | Long-press and release | Edit the area |

## Configuration {#configuration}

|     Property | Default | Description                                                                                                                                                                                                                                                                                                                                            |
|-------------:|:-------:|:-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Ask for name |  false  | Whether a name prompt will appear before creation.                                                                                                                                                                                                                                                                                                     |
|        Color | Not set | Optional color used to display the area.                                                                                                                                                                                                                                                                                                               |
|      Presets |  none   | Size and aspect ratio presets in the area size controls.                                                                                                                                                                                                                                                                                              |
|        Width |   `0`   | The fixed width for new areas. If set to `0`, this setting will be ignored.                                                                                                                                                                                                                                                                            |
|       Height |   `0`   | The fixed height for new areas. If set to `0`, this setting will be ignored.                                                                                                                                                                                                                                                                           |
| Aspect ratio |   `0`   | The fixed aspect ratio for new areas. Select a preset from the segmented control or enter a custom value in the input field. An aspect ratio is defined as width / height, so values less than `1` will be taller than they are wide, and values greater than `1` will be wider than they are tall. If set to `0`, this setting will be ignored. |

There are three aspect ratio presets:

* Square (1:1)
* Page portrait (1/sqrt(2)) - This is the default aspect ratio of an A4 page in portrait mode.
* Page landscape (sqrt(2)) - This is the default aspect ratio of an A4 page in landscape mode.
