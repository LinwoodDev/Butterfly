import 'package:butterfly/dialogs/recognition/models.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class PenHandwritingOptions extends StatelessWidget {
  final List<PenTool> selected;
  final ValueChanged<List<PenTool>> onChanged;
  final RecognitionModelStore? store;

  const PenHandwritingOptions({
    super.key,
    required this.selected,
    required this.onChanged,
    this.store,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = selected.map((e) => e.handwriting).nonNulls.toList();
    final enabled = options.length == selected.length;
    final toggle = CheckboxListTile(
      title: Text(l.autoConvertHandwriting),
      tristate: !enabled && options.isNotEmpty,
      value: enabled || options.isEmpty ? enabled : null,
      onChanged: (_) => onChanged([
        for (final pen in selected)
          pen.copyWith(
            handwriting: enabled
                ? null
                : pen.handwriting ?? const HandwritingConversion(),
          ),
      ]),
    );
    if (!enabled) return toggle;

    void update(HandwritingConversion Function(HandwritingConversion) change) =>
        onChanged([
          for (final pen in selected)
            pen.copyWith(handwriting: change(pen.handwriting!)),
        ]);

    final first = options.first;
    Widget option(
      String title,
      bool Function(HandwritingConversion) read,
      HandwritingConversion Function(HandwritingConversion, bool) change,
    ) {
      final value = read(first);
      final mixed = options.any((item) => read(item) != value);
      return CheckboxListTile(
        title: Text(title),
        tristate: mixed,
        value: mixed ? null : value,
        onChanged: (_) => update((item) => change(item, mixed || !value)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        toggle,
        _ModelPicker(
          store: store,
          modelIds: options.map((item) => item.modelId).toSet(),
          onChanged: (id) => update((item) => item.copyWith(modelId: id)),
        ),
        ExactSlider(
          header: Text(l.writingPause),
          min: HandwritingConversion.minDelay,
          max: HandwritingConversion.maxDelay,
          defaultValue: const HandwritingConversion().delay,
          sliderStep: 0.5,
          clampValue: true,
          value: first.delay,
          onChangeEnd: (v) => update((item) => item.copyWith(delay: v)),
        ),
        option(
          l.confirmHandwriting,
          (item) => item.confirm,
          (item, v) => item.copyWith(confirm: v),
        ),
        option(
          l.keepHandwriting,
          (item) => item.keepOriginal,
          (item, v) => item.copyWith(keepOriginal: v),
        ),
        option(
          l.usePenColor,
          (item) => item.usePenColor,
          (item, v) => item.copyWith(usePenColor: v),
        ),
        option(
          l.automaticFontSize,
          (item) => item.fontSize == null,
          (item, v) => item.copyWith(fontSize: v ? null : item.fontSize ?? 24),
        ),
        if (options.every((item) => item.fontSize != null))
          ExactSlider(
            header: Text(l.size),
            min: HandwritingConversion.minFontSize,
            max: HandwritingConversion.maxFontSize,
            defaultValue: 24,
            clampValue: true,
            value: first.fontSize!,
            onChangeEnd: (v) => update((item) => item.copyWith(fontSize: v)),
          ),
        DropdownButtonFormField<HandwritingTextStyle>(
          decoration: InputDecoration(labelText: l.style),
          initialValue: options.every((item) => item.style == first.style)
              ? first.style
              : null,
          items: [
            for (final style in HandwritingTextStyle.values)
              DropdownMenuItem(
                value: style,
                child: Text(switch (style) {
                  HandwritingTextStyle.normal => l.normal,
                  HandwritingTextStyle.bold => l.bold,
                  HandwritingTextStyle.italic => l.italic,
                }),
              ),
          ],
          onChanged: (v) {
            if (v != null) update((item) => item.copyWith(style: v));
          },
        ),
      ],
    );
  }
}

class _ModelPicker extends StatefulWidget {
  final Set<String?> modelIds;
  final ValueChanged<String?> onChanged;
  final RecognitionModelStore? store;

  const _ModelPicker({
    required this.modelIds,
    required this.onChanged,
    required this.store,
  });

  @override
  State<_ModelPicker> createState() => _ModelPickerState();
}

class _ModelPickerState extends State<_ModelPicker> {
  late Future<List<InstalledModel>> _models;

  @override
  void initState() {
    super.initState();
    _models = _load();
    RecognitionModelStore.changes.addListener(_refresh);
  }

  Future<List<InstalledModel>> _load() =>
      (widget.store ?? RecognitionModelStore()).list();

  void _refresh() => setState(() {
    _models = _load();
  });

  @override
  void dispose() {
    RecognitionModelStore.changes.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: FutureBuilder(
            future: _models,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(l.modelStorageError);
              final models = snapshot.data;
              if (models == null) return const LinearProgressIndicator();
              if (models.isEmpty) return Text(l.noHandwritingModel);
              final missing = widget.modelIds.nonNulls.any(
                (id) => !models.any((model) => model.id == id),
              );
              return DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: l.recognitionModel,
                  errorText: missing ? l.missingHandwritingModel : null,
                  errorMaxLines: 3,
                ),
                isExpanded: true,
                initialValue: missing || widget.modelIds.length != 1
                    ? null
                    : widget.modelIds.single ?? '',
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(
                      l.defaultHandwritingModel,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final model in models)
                    DropdownMenuItem(
                      value: model.id,
                      child: Text(model.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (id) => widget.onChanged(id == '' ? null : id),
              );
            },
          ),
        ),
        IconButton(
          tooltip: l.manageModels,
          icon: const PhosphorIcon(PhosphorIconsLight.gear),
          onPressed: () => showRecognitionModelsDialog(context),
        ),
      ],
    );
  }
}
