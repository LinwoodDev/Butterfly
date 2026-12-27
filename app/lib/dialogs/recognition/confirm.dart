import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> showModelImportConfirmation(
  BuildContext context,
  String name,
) async {
  final loc = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(loc.importModel),
          scrollable: true,
          content: Text('$name\n\n${loc.confirmModelImport}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(loc.import),
            ),
          ],
        ),
      ) ??
      false;
}
