import 'package:butterfly/api/system_information.dart';
import 'package:butterfly/services/logger.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportBugButton extends StatelessWidget {
  final String? message;
  final StackTrace? stackTrace;

  const ReportBugButton({super.key, this.message, this.stackTrace});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () =>
        showBugReportDialog(context, message: message, stackTrace: stackTrace),
    child: Text(AppLocalizations.of(context).report),
  );
}

// Reserve room for the rest of the URL and GitHub's sign-in redirect.
String _excerpt(String text, int budget) {
  final result = StringBuffer();
  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    budget -= Uri.encodeQueryComponent(character).length;
    if (budget < 0) return '$result…';
    result.write(character);
  }
  return result.toString();
}

String _diagnostics(String? message, StackTrace? stackTrace) {
  final since = DateTime.now().subtract(const Duration(minutes: 5));
  final recent = talker.history.reversed
      .where(
        (log) =>
            log.time.isAfter(since) &&
            (log.logLevel == .warning ||
                log.logLevel == .error ||
                log.logLevel == .critical),
      )
      .take(3)
      .map((log) => _excerpt(log.generateTextMessage(), 350));
  final trace = stackTrace?.toString().trim();
  return [
    if (message != null && message.isNotEmpty)
      'Error: ${_excerpt(message, 600)}',
    if (trace != null && trace.isNotEmpty)
      'Stack trace:\n${_excerpt(trace, 2200)}',
    if (recent.isNotEmpty) 'Recent logs:\n${recent.join('\n')}',
  ].join('\n\n');
}

Future<void> showBugReportDialog(
  BuildContext context, {
  String? message,
  StackTrace? stackTrace,
}) async {
  final initial = _diagnostics(message, stackTrace);
  var diagnostics = initial;
  final info = await SystemInformation.read();
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) {
      void openReport(bool includeSystemInfo) {
        launchUrl(
          info.bugReportUri(
            includeSystemInfo: includeSystemInfo,
            diagnostics: diagnostics,
          ),
          mode: .externalApplication,
        );
        Navigator.pop(context);
      }

      return AlertDialog(
        scrollable: true,
        title: Text(l10n.reportBug),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.bugReportPreview),
            const SizedBox(height: 16),
            SelectableText(info.text),
            if (initial.isNotEmpty) ...[
              const SizedBox(height: 16),
              TextFormField(
                initialValue: initial,
                minLines: 3,
                maxLines: 7,
                decoration: InputDecoration(
                  labelText: l10n.logs,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => diagnostics = value,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => openReport(false),
            child: Text(l10n.withoutSystemInfo),
          ),
          FilledButton(
            onPressed: () => openReport(true),
            child: Text(l10n.includeSystemInfo),
          ),
        ],
      );
    },
  );
}
