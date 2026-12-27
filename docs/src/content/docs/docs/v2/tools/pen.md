---
title: Pen tool
---


With this tool you can draw strokes on the infinite canvas!

Strokes are the lines that you draw using the pen.

Choose a solid color, gradient, image, or SVG for the stroke and fill in the tool properties. See [Paints](../../paints/) for the settings of each type.

This tool has many properties, as you can make a highlighter using the pen tool!

## Convert handwriting to text

Select the pen again to open its properties and enable **Automatically convert handwriting to text**.
A small **T** marks this pen in the toolbar. You can keep a second pen for sketches.

1. Use the gear beside the model picker to import a [handwriting model](/docs/v2/handwriting/#choose-a-model) on your device.
2. Choose the device default or select a specific model for this pen.
3. Write on the canvas, then pause for two seconds. You can adjust the pause from 0.5 to 10 seconds.

Each recognized line becomes editable text. Writing again before recognition finishes
includes the previous strokes in the next attempt. Undo restores the ink in one step.
If the selected model is missing, your strokes stay on the canvas.

Enable **Review before converting** to correct individual lines. Clear a line to
leave it handwritten, or cancel to keep all the strokes. **Keep original handwriting**
places the text below the ink. By default, text uses the pen color and fits the
height of each line. You can also choose a fixed size, bold or italic text.

## How to ~~Pen~~ Highlighter

The pen tool can be used as a highlighter if you want!

### Follow these steps or the video below

First, add a new pen tool into the toolbar

1. Press the + button in the toolbar!
2. Add a pen
3. Hold the new pen icon to move it
    - Note: when moving any tool, make sure to modify the settings in the behaviors tab to make sure
      the correct tool is activated for each input

Then, modify the new pen

1. Open the properties panel of the new pen by pressing it again
2. Rename the pen by double tapping the tool's name.
3. After renaming the pen to highlighter, change the icon to match the highlighter look by pressing
   the icon

Finally, after modifying the tool's appearance. It's time to modify the properties!

1. Change the stroke width to a big number, for example, 50.
   Highlighters have big strokes after all
2. Set thinning to 0.  
   Highlighters don't have variable stroke width.
3. Also set the smoothing to 0.  
   Smoothing is something that highlighters never make.
4. Set the streamline to MAX (1)  
   to make the highlighter's strokes look more like lines :]
5. Change the [paint alpha](../../paints/#solid-color) to 50 or similar.
   this makes sure the strokes under the highlighting are visible.

### This video demonstrates how to apply the guide above

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  Your browser does not support the video tag.
</video>

**Congratulations, you now have a highlighter!**

## Configuration

|        Property |          Default          | Description                                                                                             |
|----------------:|:-------------------------:|:--------------------------------------------------------------------------------------------------------|
|  Zoom dependent |           false           | This will change the stroke width based on the zoom level.                                              |
|   Combine paths |           false           | This will merge all strokes it touches into one path                                                    |
| Shape Detection |    false (Delay: 0.5s)    | This will try to detect shapes while drawing. If a shape is detected, it will be replaced by the shape. |
|    Stroke width |             5             | The width of the stroke                                                                                 |
|        Thinning |            0.4            | This effect of pressure on the stroke size                                                              |
|       Smoothing |            0.5            | This will smooth the edges of the stroke.                                                               |
|      Streamline |            0.3            | How much the pen will follow the movement of the mouse.                                                 |
|          Stroke |    Solid Color (Black)    | [Paint](../../paints/) used along the pen path.                                                             |
|            Fill | Solid Color (Transparent) | [Paint](../../paints/) used inside an enclosed path.                                                        |
