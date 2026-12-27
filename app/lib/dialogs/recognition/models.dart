import 'package:butterfly/dialogs/delete.dart';
import 'package:butterfly/dialogs/recognition/confirm.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show SelectedFile, SystemFileDialogs;
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Future<void> showRecognitionModelsDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (_) => RecognitionModelsDialog(store: RecognitionModelStore()),
    );

class RecognitionModelsDialog extends StatefulWidget {
  final RecognitionModelStore store;
  final Future<SelectedFile?> Function(String) pickModel;

  const RecognitionModelsDialog({
    super.key,
    required this.store,
    this.pickModel = _pickModel,
  });

  static Future<SelectedFile?> _pickModel(String title) =>
      SystemFileDialogs.pickFile(extensions: ['bfly'], dialogTitle: title);

  @override
  State<RecognitionModelsDialog> createState() =>
      _RecognitionModelsDialogState();
}

class _RecognitionModelsDialogState extends State<RecognitionModelsDialog> {
  List<InstalledModel> _models = [];
  String? get _selected => _models.firstOrNull?.id;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh([Future<void> Function()? change]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final store = widget.store;
    try {
      if (change != null) await change();
      _models = await store.list();
    } catch (error) {
      _error = error;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final SelectedFile? file;
    try {
      file = await widget.pickModel(AppLocalizations.of(context).importModel);
    } catch (error) {
      if (mounted) setState(() => _error = error);
      return;
    }
    if (file == null || !mounted) return;
    final confirmed = await showModelImportConfirmation(context, file.name);
    if (!confirmed || !mounted) return;
    await _refresh(() async {
      await widget.store.importModel(
        await file!.readAsBytes(),
        transferOwnership: true,
      );
    });
  }

  Future<void> _delete(InstalledModel model) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const DeleteDialog(),
    );
    if (confirmed == true && mounted) {
      await _refresh(() => widget.store.delete(model.id));
    }
  }

  String _details(InstalledModel model) {
    final locales = LocaleNames.of(context);
    final languages = model.languages.map(
      (code) => locales?.nameOf(code.replaceAll('-', '_')) ?? code,
    );
    return [
      if (languages.isNotEmpty) languages.join(', '),
      if (model.license.isNotEmpty) model.license,
      '${(model.size / 1000000).toStringAsFixed(1)} MB',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // The calling dialog reads the installed models as soon as we close.
    canPop: !_busy,
    child: _buildDialog(context),
  );

  Widget _buildDialog(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return ResponsiveAlertDialog(
      title: Text(loc.handwritingModels),
      constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
      leading: IconButton.outlined(
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
        icon: const PhosphorIcon(PhosphorIconsLight.x),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(loc.handwritingModelsDescription),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _error is FormatException
                      ? loc.invalidHandwritingModel
                      : loc.modelStorageError,
                  style: TextStyle(color: ColorScheme.of(context).error),
                ),
              ),
            if (_models.isNotEmpty)
              RadioGroup<String>(
                groupValue: _selected,
                onChanged: (id) {
                  if (id != null && id != _selected) {
                    _refresh(() => widget.store.setDefault(id));
                  }
                },
                child: Column(
                  children: [
                    for (final model in _models)
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              value: model.id,
                              enabled: !_busy,
                              title: Text(model.name),
                              subtitle: Text(_details(model)),
                            ),
                          ),
                          IconButton(
                            tooltip: loc.delete,
                            onPressed: _busy ? null : () => _delete(model),
                            icon: const PhosphorIcon(PhosphorIconsLight.trash),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (_error != null)
          TextButton(onPressed: _refresh, child: Text(loc.refresh)),
        FilledButton.icon(
          onPressed: _busy ? null : _import,
          icon: const PhosphorIcon(PhosphorIconsLight.arrowSquareIn),
          label: Text(loc.importModel),
        ),
      ],
    );
  }
}
