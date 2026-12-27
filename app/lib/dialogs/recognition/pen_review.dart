import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/visualizer/text.dart';
import 'package:material_ui/material_ui.dart';

import 'preview.dart';

/// Each field corresponds to one ink line. An empty field leaves its strokes
/// untouched, so deleting text never shifts another line onto the wrong ink.
Future<List<String>?> reviewPenHandwriting(
  BuildContext context,
  InkSelection ink,
  List<String> texts,
) {
  final lines = List.of(texts);
  final preview = ink.preview();
  return showDialog<List<String>>(
    context: context,
    builder: (context) {
      final loc = AppLocalizations.of(context);
      final material = MaterialLocalizations.of(context);
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.all(16),
          title: Text(loc.confirmHandwriting),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                HandwritingPreview(preview),
                for (final (i, text) in texts.indexed)
                  TextFormField(
                    initialValue: text,
                    textDirection: textDirectionFor(lines[i]),
                    decoration: InputDecoration(
                      labelText: texts.length == 1
                          ? loc.recognizedText
                          : '${loc.recognizedText} ${material.formatDecimal(i + 1)}',
                      hintText: loc.keepHandwriting,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      filled: true,
                    ),
                    textInputAction: i + 1 < texts.length
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onChanged: (value) => setState(() => lines[i] = value),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(material.cancelButtonLabel),
            ),
            FilledButton(
              onPressed: lines.any((line) => line.trim().isNotEmpty)
                  ? () => Navigator.pop(context, lines)
                  : null,
              child: Text(loc.convertToText),
            ),
          ],
        ),
      );
    },
  );
}
