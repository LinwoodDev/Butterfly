import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:material_ui/material_ui.dart';
import 'package:material_leap/material_leap.dart';

import 'ink.dart';

/// Returns one undoable edit, or null if the handwriting is no longer current.
DocumentEvent? recognitionEdit(
  DocumentLoadSuccess state,
  InkSelection ink,
  ({String text, bool replace}) result,
) {
  if (result.text.trim().isEmpty || ink.lines.isEmpty) return null;
  final first = ink.strokes.first.element;
  final heights = ink.lines.map((line) => line.bounds.height).toList()..sort();
  final size = heights[heights.length ~/ 2].clamp(1.0, double.infinity);
  final position = result.replace
      ? ink.bounds.topLeft
      : ink.bounds.bottomLeft + Offset(0, size / 2);
  final label = TextElement(
    id: createUniqueId(),
    collection: result.replace ? first.collection : state.currentCollection,
    position: position.toPoint(),
    foreground: first.property.paint.previewColor,
    constraint: const ElementConstraint(includeArea: false),
    area: text.TextArea(
      paragraph: text.TextParagraph(
        property: text.DefinedParagraphProperty(
          span: text.DefinedSpanProperty(size: size),
        ),
        textSpans: [text.TextSpan(text: result.text)],
      ),
    ),
  );
  if (!result.replace) {
    return ElementsCreated(
      [label],
      pageName: state.pageName,
      layer: state.currentLayer,
    );
  }

  // Another collaborator might have edited the selection during recognition.
  final originals = {
    for (final stroke in ink.strokes) stroke.element.id: stroke.element,
  };
  if (originals.containsKey(null) || originals.length != ink.strokes.length) {
    return null;
  }
  for (final layer in state.page.layers) {
    for (final element in layer.content) {
      final expected = originals.remove(element.id);
      if (expected != null && expected != element) return null;
    }
  }
  if (originals.isNotEmpty) return null;

  // Keep the first stroke's layer and stacking position. Empty replacements
  // remove the other selected strokes, including those on other layers.
  return ElementsChanged({
    for (final stroke in ink.strokes)
      stroke.element.id!: [if (stroke.element.id == first.id) label],
  }, pageName: state.pageName);
}
