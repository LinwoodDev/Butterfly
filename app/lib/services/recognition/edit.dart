import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/visualizer/text.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:material_ui/material_ui.dart';
import 'package:material_leap/material_leap.dart';

import 'ink.dart';

TextElement _label(
  String value,
  Offset position,
  text.DefinedSpanProperty span,
  String collection,
  SRGBColor color,
) => TextElement(
  id: createUniqueId(),
  collection: collection,
  position: position.toPoint(),
  foreground: color,
  constraint: const ElementConstraint(includeArea: false),
  area: text.TextArea(
    paragraph: text.TextParagraph(
      property: text.DefinedParagraphProperty(
        span: span,
        alignment: textDirectionFor(value) == TextDirection.rtl
            ? .right
            : .left,
      ),
      textSpans: [text.TextSpan(text: value)],
    ),
  ),
);

// Another collaborator might have edited, moved or deleted a stroke while
// recognition was running. Never replace ambiguous IDs across layers.
bool _unchanged(DocumentPage page, InkSelection ink, {String? layer}) {
  final originals = {
    for (final stroke in ink.strokes) stroke.element.id: stroke,
  };
  if (originals.containsKey(null) || originals.length != ink.strokes.length) {
    return false;
  }
  final seen = <String>{};
  for (final current in page.layers) {
    for (final element in current.content) {
      final expected = originals[element.id];
      if (expected == null) continue;
      final originalLayer = layer ?? expected.layer;
      if ((originalLayer != null && current.id != originalLayer) ||
          expected.element != element ||
          !seen.add(element.id!)) {
        return false;
      }
    }
  }
  return seen.length == originals.length;
}

/// Returns one undoable edit, or null if the handwriting is no longer current.
DocumentEvent? recognitionEdit(
  DocumentLoadSuccess state,
  InkSelection ink,
  ({String text, bool replace}) result,
) {
  if (result.text.trim().isEmpty ||
      ink.lines.isEmpty ||
      !_unchanged(state.page, ink)) {
    return null;
  }
  final first = ink.strokes.first.element;
  final heights =
      ink.lines.map((line) => line.recognitionBounds.height).toList()..sort();
  final size = heights[heights.length ~/ 2].clamp(1.0, double.infinity);
  final position = result.replace
      ? ink.bounds.topLeft
      : ink.bounds.bottomLeft + Offset(0, size / 2);
  final label = _label(
    result.text,
    position,
    text.DefinedSpanProperty(size: size),
    result.replace ? first.collection : state.currentCollection,
    first.property.paint.previewColor,
  );
  if (!result.replace) {
    return ElementsCreated(
      [label],
      pageName: state.pageName,
      layer: state.currentLayer,
    );
  }
  // Keep the first stroke's layer and stacking position. Empty replacements
  // remove the other selected strokes, including those on other layers.
  return ElementsChanged({
    for (final stroke in ink.strokes)
      stroke.element.id!: [if (stroke.element.id == first.id) label],
  }, pageName: state.pageName);
}

/// Convert a writing pause into a single history entry. Each text corresponds
/// to an ink line. An unrecognized line always keeps its original strokes.
DocumentEvent? penRecognitionEdit(
  DocumentLoadSuccess state,
  InkSelection ink,
  List<String> texts,
  HandwritingConversion options,
  String layer,
) {
  if (texts.length != ink.lines.length ||
      !_unchanged(state.page, ink, layer: layer)) {
    return null;
  }
  final additions = <TextElement>[];
  final replacements = <String, List<PadElement>>{};
  var bottom = ink.bounds.bottom;
  for (final (index, line) in ink.lines.indexed) {
    final value = texts[index].trim();
    if (value.isEmpty) continue;
    final first = line.strokes.first.element;
    final size =
        options.fontSize ??
        line.recognitionBounds.height.clamp(1.0, double.infinity);
    final position = options.keepOriginal
        ? Offset(line.bounds.left, bottom + size / 2)
        : line.bounds.topLeft;
    final label = _label(
      value,
      position,
      text.DefinedSpanProperty(
        size: size,
        fontWeight: options.style == .bold ? text.kFontWeightBold : null,
        italic: options.style == .italic ? true : null,
      ),
      first.collection,
      options.usePenColor ? first.property.paint.previewColor : SRGBColor.black,
    );
    if (options.keepOriginal) {
      additions.add(label);
      bottom = position.dy + size;
    } else {
      for (final stroke in line.strokes) {
        replacements[stroke.element.id!] = [
          if (stroke.element.id == first.id) label,
        ];
      }
    }
  }
  if (additions.isNotEmpty) {
    return ElementsCreated(additions, pageName: state.pageName, layer: layer);
  }
  if (replacements.isEmpty) return null;
  return ElementsChanged(replacements, pageName: state.pageName);
}
