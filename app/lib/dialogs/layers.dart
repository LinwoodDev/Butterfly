import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_leap/material_leap.dart';

class MoveToLayerDialog extends StatefulWidget {
  final List<String> elementIds;
  final DocumentLoadSuccess? sourceState;

  const MoveToLayerDialog({
    super.key,
    required this.elementIds,
    this.sourceState,
  });

  @override
  State<MoveToLayerDialog> createState() => MoveToLayerDialogState();
}

class MoveToLayerDialogState extends State<MoveToLayerDialog> {
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DocumentBloc>();
    final state = widget.sourceState ?? bloc.state;
    final layers = state.page?.layers;
    return AlertDialog(
      title: Text(AppLocalizations.of(context).moveToLayer),
      scrollable: true,
      content: Column(
        mainAxisSize: .min,
        children:
            layers?.reversed
                .map(
                  (layer) => ListTile(
                    title: Text(
                      layer.name.isEmpty
                          ? AppLocalizations.of(context).layer
                          : layer.name,
                    ),
                    onTap: () {
                      bloc.add(
                        ElementsLayerMoved(
                          widget.elementIds,
                          layer.id ?? '',
                          pageName: state.pageName,
                        ),
                      );
                      Navigator.pop(context);
                    },
                  ),
                )
                .toList() ??
            [],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () async {
            final result = await showDialog<String>(
              context: context,
              builder: (context) => NameDialog(
                validator: defaultNameValidator(
                  context,
                  layers?.map((e) => e.name).toList() ?? [],
                ),
              ),
            );
            if (!context.mounted) return;
            if (result != null && !bloc.isClosed) {
              bloc.add(
                ElementsLayerConverted(
                  widget.elementIds,
                  result,
                  state.pageName,
                ),
              );
            }
            Navigator.pop(context);
          },
          child: Text(AppLocalizations.of(context).createLayer),
        ),
      ],
    );
  }
}
