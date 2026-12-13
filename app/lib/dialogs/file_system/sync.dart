import 'package:butterfly/visualizer/connection.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../services/sync.dart';
import '../sync.dart';

class SyncButton extends StatelessWidget {
  final String? selectedRemote;

  const SyncButton({super.key, this.selectedRemote});

  @override
  Widget build(BuildContext context) {
    final service = context.read<SyncService>();
    return StreamBuilder<SyncOverview>(
      stream: service.overviewStream,
      builder: (context, snapshot) {
        final overview = snapshot.data;
        final status = overview?.status;
        final pendingFiles = overview?.pendingFiles ?? 0;
        final cachedFiles = overview?.cachedFiles ?? 0;
        final progress = status == .syncing ? overview?.progress : null;
        final percentage = progress == null
            ? ''
            : ' ${(progress * 100).floor()}%';
        final button = IconButton(
          icon: status == .syncing
              ? SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    value: progress,
                    backgroundColor: ColorScheme.of(context)
                        .surfaceContainerHighest,
                    strokeWidth: 2,
                    color: status?.getColor(ColorScheme.of(context)),
                  ),
                )
              : PhosphorIcon(
                  status.getIcon(),
                  textDirection: .ltr,
                  color: status?.getColor(ColorScheme.of(context)),
                ),
          tooltip:
              '${status.getLocalizedName(context)}$percentage · '
              '$cachedFiles ${AppLocalizations.of(context).caches}',
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => SyncDialog(selectedRemote: selectedRemote),
          ),
        );
        if (pendingFiles <= 0) return button;
        return Badge(label: Text(pendingFiles.toString()), child: button);
      },
    );
  }
}
