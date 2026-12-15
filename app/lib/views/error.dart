import 'package:butterfly/widgets/error_trace.dart';
import 'package:butterfly/dialogs/bug_report.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ErrorPage extends StatelessWidget {
  final String message;
  final StackTrace? stackTrace;
  const ErrorPage({super.key, this.message = '', this.stackTrace});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).error)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  maxWidth: 600,
                ),
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: .center,
                        children: [
                          Flexible(
                            child: SelectableText(
                              message,
                              style: TextTheme.of(context).titleLarge,
                              textAlign: .center,
                            ),
                          ),
                          IconButton(
                            icon: const PhosphorIcon(PhosphorIconsLight.copy),
                            tooltip: AppLocalizations.of(context).copy,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: message));
                            },
                          ),
                        ],
                      ),
                    ),
                    if (stackTrace != null) ErrorTrace(stackTrace!),
                    Row(
                      mainAxisAlignment: .center,
                      children: [
                        ReportBugButton(
                          message: message,
                          stackTrace: stackTrace,
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final router = GoRouter.of(context);
                            if (router.canPop()) {
                              router.pop();
                            } else {
                              router.go('/');
                            }
                          },
                          child: Text(AppLocalizations.of(context).back),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
