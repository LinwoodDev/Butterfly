import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'models.dart';

typedef RecognitionResult = ({String text, bool replace});

Future<RecognitionResult?> showRecognitionDialog(
  BuildContext context,
  InkSelection selection, {
  bool editable = true,
}) => showDialog<RecognitionResult>(
  context: context,
  builder: (_) => RecognitionDialog(
    selection: selection,
    store: RecognitionModelStore(),
    editable: editable,
  ),
);

class RecognitionDialog extends StatefulWidget {
  final InkSelection selection;
  final RecognitionModelStore store;
  final bool editable;
  final Future<String> Function(
    InkSelection selection,
    LoadedModel model, {
    bool Function()? cancelled,
  })
  recognize;

  const RecognitionDialog({
    super.key,
    required this.selection,
    required this.store,
    this.editable = true,
    this.recognize = recognizeHandwriting,
  });

  @override
  State<RecognitionDialog> createState() => _RecognitionDialogState();
}

class _RecognitionDialogState extends State<RecognitionDialog> {
  final _text = TextEditingController();
  late final _preview = widget.selection.preview();
  List<InstalledModel> _models = [];
  String? _selected;
  bool _busy = false;
  bool _failed = false;
  bool _replace = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _refresh({String? choose, bool retry = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final store = widget.store;
      if (choose != null) {
        await store.setDefault(choose);
      } else {
        final models = await store.list();
        if (!mounted) return;
        _models = models;
        choose = models.firstOrNull?.id;
      }
      if (!mounted) return;
      // Preserve the user's corrections when returning from model management.
      if (choose == _selected && !_failed && !retry) return;
      setState(() {
        _selected = choose;
        _replace = false;
        _failed = false;
        _text.clear();
      });
      if (choose == null) return;
      final model = await store.load(choose);
      if (!mounted) return;
      final result = await widget.recognize(
        widget.selection,
        model,
        cancelled: () => !mounted,
      );
      if (mounted) _text.text = result;
    } catch (_) {
      if (mounted) _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _manage() async {
    await showRecognitionModelsDialog(context);
    if (mounted) await _refresh();
  }

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: _text.text));
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.copyTitle)));
      Navigator.of(context).pop();
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ready = !_busy && !_failed && _selected != null;
    final canSubmit = ready && _text.text.trim().isNotEmpty;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            spacing: 16,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.recognizeText,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
              FutureBuilder<Uint8List>(
                future: _preview,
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
                        semanticLabel: l.preview,
                      ),
                    ),
                  );
                },
              ),
              if (_models.isNotEmpty)
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l.recognitionModel,
                          filled: true,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selected,
                            isExpanded: true,
                            isDense: true,
                            items: [
                              for (final model in _models)
                                DropdownMenuItem(
                                  value: model.id,
                                  child: Text(
                                    model.name,
                                    maxLines: 1,
                                    overflow: .ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: _busy
                                ? null
                                : (id) => _refresh(choose: id),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l.manageModels,
                      icon: const PhosphorIcon(PhosphorIconsLight.gear),
                      onPressed: _busy ? null : _manage,
                    ),
                  ],
                )
              else if (!_busy) ...[
                if (!_failed) Text(l.noRecognitionModels),
                FilledButton.tonal(
                  onPressed: _manage,
                  child: Text(l.manageModels),
                ),
              ],
              if (_busy)
                LinearProgressIndicator(semanticsLabel: l.loading)
              else if (_failed) ...[
                Text(
                  l.recognitionFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                TextButton(
                  onPressed: () => _refresh(retry: true),
                  child: Text(l.recognizeAgain),
                ),
              ] else if (ready) ...[
                TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l.recognizedText,
                    hintText: l.noTextRecognized,
                    floatingLabelBehavior: .always,
                    filled: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (widget.editable)
                  CheckboxListTile(
                    value: _replace,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: .leading,
                    title: Text(l.replaceOriginal),
                    onChanged: (value) =>
                        setState(() => _replace = value ?? false),
                  ),
                Wrap(
                  alignment: .end,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: canSubmit ? _copy : null,
                      child: Text(l.copy),
                    ),
                    if (widget.editable)
                      FilledButton(
                        onPressed: canSubmit
                            ? () => Navigator.pop<RecognitionResult>(context, (
                                text: _text.text,
                                replace: _replace,
                              ))
                            : null,
                        child: Text(_replace ? l.replace : l.insert),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
