import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ErrorTrace extends StatelessWidget {
  final StackTrace stackTrace;

  const ErrorTrace(this.stackTrace, {super.key});

  @override
  Widget build(BuildContext context) {
    final trace = stackTrace.toString().trim();
    if (trace.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return ExpansionTile(
      title: Text(l10n.stackTrace),
      leading: IconButton(
        tooltip: l10n.copy,
        icon: const PhosphorIcon(PhosphorIconsLight.copy),
        onPressed: () => Clipboard.setData(ClipboardData(text: trace)),
      ),
      children: [
        SelectableText(trace, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
