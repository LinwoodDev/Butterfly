import 'dart:typed_data';

import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HandwritingPreview extends StatelessWidget {
  final Future<Uint8List> preview;

  const HandwritingPreview(this.preview, {super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: preview,
    builder: (context, snapshot) {
      final data = snapshot.data;
      if (data == null) return const SizedBox.shrink();
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: Colors.white,
          child: Image.memory(
            data,
            height: 112,
            fit: BoxFit.contain,
            semanticLabel: AppLocalizations.of(context).preview,
          ),
        ),
      );
    },
  );
}
