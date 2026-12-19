---
title: Shortcuts
---

Shortcuts are a way to map specific inputs to an action that influences the editor.

## Configure shortcuts {#configure}

To begin, go to `Settings` → `Inputs` and then select the input method you want to configure, such
as `Mouse`, `Touch`, `Keyboard` or `Stylus`. You will be presented with a list of configurable inputs
and the actions they are currently mapped to.

These actions are divided into [tool activators](#tool-activators)
and [document actions](#document-actions).

**Note:** Assigning a double- or triple-tap shortcut buffers normal pointer input
for the corresponding mouse button, touch input, or stylus input. A short single
tap is released after a 500 ms wait following release. Moving more than 18 logical
pixels from the initial position releases the buffered input immediately, so
drawing does not have to wait for the tap timeout. Set both shortcuts for that
input to `None` to remove this buffering. Keyboard hold shortcuts and two- or
three-finger tap shortcuts do not enable it.

## Tool activators {#tool-activators}

You can customize your controls by changing which tools your inputs map to.

**Note:** Tool activators will be ignored while certain tools are selected, such as the Select tool,
the Label tool, and the Area tool.

* `None`: Nothing will happen when using this input.
* `Active Tool`: The input will act as the currently selected tool on the toolbar.
* `Hand Tool`: The input will use the hand tool as a [temporary tool](../tools#temporary-tools),
  allowing you to move around the canvas.
* `Presets`: Choose a tool preset from a core or user pack to use as a
  [temporary tool](../tools#temporary-tools), independently of the toolbar. Shortcut labels show the tool name followed by the pack name. Settings
  store only the pack and preset path, so updates to the preset also apply to the input.
* `Specific Tool on Toolbar`: The input will use the specified tool on the toolbar as
  a [temporary tool](../tools#temporary-tools), based on the position you specify. Positions are
  counted
  starting from the left, so if you specify position `1`, the first tool on the left will be
  selected. See the screenshot below for an example of how position numbers are counted. For
  information about how to reorder your tools,
  see [Customizing the Toolbar](../intro/#customizing-the-toolbar).

![toolbar numbered](toolbar_numbered.png)

## Document actions {#document-actions}

* `None`: Nothing happens
* `Long press`: Opens the [Context menu](../context_menu)
* `Search`: Searches the document for pages and tools
* `Undo`: Triggers the [Undo tool](../tools/undo)
* `Redo`: Triggers the [Redo tool](../tools/redo)
* `Background`: Opens the [Background dialog](../background)
* `Save`: Saves the document state
* `Change path`: Changes where the document is stored relative to the `Documents` folder
  in [Data directory](../storage/#data-directory).
* `Zoom in`: Zooms into the canvas at the current position. See [Camera](../utilities/#camera).
* `Zoom out`: Zooms out of the canvas at the current position. See [Camera](../utilities/#camera).
* `Rotate left`: Rotates the canvas counter-clockwise. See [Camera](../utilities/#camera).
* `Rotate right`: Rotates the canvas clockwise. See [Camera](../utilities/#camera).
* `Full screen`: Toggles [Full screen](../tools/full_screen)
* `Hide UI`: Hides everything except the canvas. To leave this view, click the `Exit` button on the
  bottom right.
* `Next page`: Navigates to the next [page](../pages)
* `Previous page`: Navigates to the previous [page](../pages)
* `Select all`: Selects all elements on the canvas
* `Paste`: Pastes the clipboard
* `Tool 1-10`: Switches the active tool to the specified toolbar position

The canvas rotation and zoom step can be changed in `Settings` → `Behaviours`.

---

## Mouse

### Mouse configurations

|                  Property | Default | Description                                                               |
|--------------------------:|:-------:|:--------------------------------------------------------------------------|
| Hide cursor while drawing |  true   | Hides the mouse pointer while you draw, so it does not cover your stroke. |

### Mouse shortcuts

**Tool activators**:

* `Left`: When holding the left mouse button. Defaults to `Active Tool`
* `Middle`: When holding the mouse wheel. Defaults to `Hand Tool`
* `Right`: When holding the right mouse button. Defaults to `Toolbar Position 2`
* `Back`: When clicking 4th mouse button at the side of some mice.
* `Forward`: When clicking 5th mouse button at the side of some mice.

**Document actions**:

*By default, the mouse document actions are all set to `None`.*

* `Double Left`: A double click on the left mouse button
* `Triple Left`: A triple click on the left mouse button
* `Double Middle`: A double click on the mouse wheel
* `Triple Middle`: A triple click on the mouse wheel
* `Double Right`: A double click on the right mouse button
* `Triple Right`: A triple click on the right mouse button
* `Double Back`: A double click on the 4th mouse button at the side of some mice
* `Triple Back`: A triple click on the 4th mouse button at the side of some mice
* `Double Forward`: A double click on the 5th mouse button at the side of some mice
* `Triple Forward`: A triple click on the 5th mouse button at the side of some mice

## Touch

### Touch configurations

|        Property | Default | Description                                                                                 |
|----------------:|:-------:|:--------------------------------------------------------------------------------------------|
|  Input gestures |  true   | Lets you move and zoom the canvas with touch gestures, even while drawing tool is selected. |
| Move on gesture |  true   | Lets multi-touch gestures move the canvas instead of interacting with note content.         |

### Touch shortcuts

**Tool activators**:

* `Touch`: When touching the screen. Defaults to `Active Tool`

**Document actions**:

*By default, the touch document actions are all set to `None`.*

* `Double press action`: A double-tap
* `Triple press action`: A triple-tap
* `Two finger tap`: A simultaneous two-finger tap
* `Three finger tap`: A simultaneous three-finger tap

## Keyboard {#keyboard}

Under **Settings → Inputs → Keyboard**, use **Hold shortcuts** for tool activators,
**General** and **Project** for document actions, and **Label** for
[label formatting](#editing-a-label).

Select an action and press the new key combination. If another action already
uses it, change that binding first. Use the reset button to restore a default.
If a new default conflicts with a saved custom shortcut after an update, the
custom shortcut keeps working. Keyboard settings show both conflicting actions.

### Hold shortcuts

*There is no default configuration. You may add any key mappings
to **tool activators**.*

### General

* `Ctrl` + `N`: New file
* `Ctrl` + `Shift` + `N`: New file from template
* `Ctrl` + `Shift` + `S`: Export file
* `Ctrl` + `Shift` + `E`: Export file (text based)
* `Ctrl` + `Alt` + `Shift` + `E`: Export file as image
* `Ctrl` + `Shift` + `P`: Export file as PDF
* `Ctrl` + `Alt` + `E`: Export file as SVG
* `Ctrl` + `Alt` + `P`: Open packs
* `Ctrl` + `Alt` + `S`: Open settings
* `Escape`: Escape

### Project

* `Ctrl` + `K`: Open search
* `Ctrl` + `Z`: Undo
* `Ctrl` + `Y`: Redo
* `Ctrl` + `Shift` + `B`: Open background dialog
* `Ctrl` + `S`: Save
* `Alt` + `S`: Change path
* `Ctrl` + `+`: Zoom in
* `Ctrl` + `-`: Zoom out
* `Ctrl` + `Shift` + `Left`: Rotate canvas left
* `Ctrl` + `Shift` + `Right`: Rotate canvas right
* Hold `Shift` + `Space` and drag with a mouse or stylus: Rotate around the center of the canvas (configurable under Settings → Inputs → Keyboard → Project)
* `F11`: Full screen
* `F12`: Hide UI
* `Arrow Right`: Next slide in presentation
* `Arrow Left`: Previous slide in presentation
* `Page Down`: Next page
* `Page Up`: Previous page
* `Ctrl` + `Space`: Pause presentation
* `Ctrl` + `A`: Select all
* `Ctrl` + `V`: Pastes the clipboard
* `Ctrl` + (`1` - `0`): Switch to tool

### Editing a label

These shortcuts work while editing a label. On macOS and iOS, you can also
use `Command` in place of `Ctrl` for the default label shortcuts.

| Shortcut | Rich text | Markdown |
| --- | --- | --- |
| `Ctrl` + `B` | Bold | Bold |
| `Ctrl` + `I` | Italic | Italic |
| `Ctrl` + `U` | Underline | — |
| `Ctrl` + `Shift` + `X` | Strikethrough | Strikethrough |
| `Ctrl` + Backtick | — | Inline code |
| `Ctrl` + `L` | Align left | — |
| `Ctrl` + `E` | Center | — |
| `Ctrl` + `R` | Align right | — |
| `Ctrl` + `J` | Justify | — |

Select text to format it, or use a shortcut before typing. In Markdown, the
shortcut wraps the selection in markers or places the cursor between them.

## Stylus

### Stylus configurations

|                Property |              Values              | Description                                                                                                             |
|------------------------:|:--------------------------------:|:------------------------------------------------------------------------------------------------------------------------|
|       Stylus only input | Automatic, Always on, Always off | Prevents accidental marks from your hand or mouse when only stylus input can draw.                                      |
| Show stylus only toggle |           true, false            | Shows a quick stylus-only switch in the editor after Butterfly detects a stylus.                                        |
|         Ignore pressure |       Never, First, Always       | Controls whether a stylus pressure changes the stroke and works around inaccurate pressure readings from some styluses. |

### Stylus shortcuts

By default, the stylus is configured to function with the
following **tool activators**:

* `Stylus`: Using the stylus normally. Defaults to `Active Tool`
* `Inverted Stylus`: Using the stylus in inverted mode. Defaults to the core path eraser preset (existing saved mappings are preserved)
* `First`: While holding its primary button, if supported. Defaults to  `Toolbar Position 3` (often
  path-eraser)
* `Second`: While holding its secondary button, if supported. Defaults to `Toolbar Position 2`

*By default, the stylus **document actions** are all set to `None`.*

* `Double Stylus`: Double-tapping using a stylus
* `Triple Stylus`: Triple-tapping using a stylus
* `Double Inverted Stylus`: Double-tapping using a stylus in inverted mode
* `Triple Inverted Stylus`: Triple-tapping using a stylus in inverted mode
* `Double First`: Double-tapping using a stylus while holding its primary button
* `Triple First`: Triple-tapping using a stylus while holding its primary button
* `Double Second`: Double-tapping using a stylus while holding its secondary button
* `Triple Second`: Triple-tapping using a stylus while holding its secondary button
