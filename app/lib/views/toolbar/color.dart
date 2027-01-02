import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/packs/select.dart';
import 'package:butterfly/views/toolbar/view.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:butterfly/api/palette.dart';

import '../../bloc/document_bloc.dart';

enum ColorPickerToolbarAction { delete, pin, eyeDropper }

class ColorToolbarView extends StatefulWidget implements PreferredSizeWidget {
  final SRGBColor color;
  final List<Widget> actions;
  final ValueChanged<SRGBColor> onChanged;
  final void Function(BuildContext)? onEyeDropper;
  final double? strokeWidth;
  final void Function(double)? onStrokeWidthChanged;

  const ColorToolbarView({
    super.key,
    required this.color,
    required this.onChanged,
    this.onEyeDropper,
    this.actions = const [],
    this.strokeWidth,
    this.onStrokeWidthChanged,
  });

  @override
  State<ColorToolbarView> createState() => _ColorToolbarViewState();

  @override
  Size get preferredSize => kToolbarSmall;
}

class _ColorToolbarViewState extends State<ColorToolbarView> {
  late final PaletteStore _palettes;
  final ScrollController _scrollController = .new();
  Future<PackItem<ColorPalette>?>? _colorPalette;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().state;
    _palettes = PaletteStore(context.read<ButterflyFileSystem>(), settings);
    _colorPalette = _palettes.load(settings.selectedPalette);
  }

  @override
  void didUpdateWidget(covariant ColorToolbarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color ||
        oldWidget.onEyeDropper != widget.onEyeDropper ||
        oldWidget.actions != widget.actions) {
      setState(() {});
    }
  }

  Future<void> _updatePalette(
    PackItem<ColorPalette> selected,
    PaletteEdit edit,
  ) async {
    final updated = await _palettes.save(selected, edit);
    if (!mounted) return;
    if (updated == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).conflict)),
      );
    }
    setState(() {
      _colorPalette = updated == null
          ? _palettes.load(selected.location)
          : Future.value(updated);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _addColor(PackItem<ColorPalette>? selected) async {
    final settingsCubit = context.read<SettingsCubit>();
    final response =
        await showDialog<ColorPickerResponse<ColorPickerToolbarAction>>(
          context: context,
          builder: (context) => ColorPicker<ColorPickerToolbarAction>(
            value: widget.color,
            suggested: settingsCubit.state.recentColors,
            secondaryActions: widget.onEyeDropper == null
                ? null
                : (close) => [
                    OutlinedButton(
                      onPressed: () =>
                          close(ColorPickerToolbarAction.eyeDropper),
                      child: Text(AppLocalizations.of(context).eyeDropper),
                    ),
                  ],
            primaryActions: _colorPalette == null
                ? null
                : (close) => [
                    OutlinedButton(
                      onPressed: () => close(ColorPickerToolbarAction.pin),
                      child: Text(AppLocalizations.of(context).pin),
                    ),
                  ],
          ),
        );
    if (response == null) return;
    final srgb = response.toSRGB();
    if (response.action == .eyeDropper) {
      widget.onEyeDropper?.call(context);
      return;
    }
    widget.onChanged(srgb);
    if (response.action != .pin) {
      settingsCubit.addRecentColors(srgb);
      return;
    }
    if (selected != null) {
      _updatePalette(selected, pinPaletteColor(srgb));
    }
  }

  void _changeColor(
    PackItem<ColorPalette> palette,
    int index,
    SRGBColor value,
  ) async {
    final settingsCubit = context.read<SettingsCubit>();
    final response =
        await showDialog<ColorPickerResponse<ColorPickerToolbarAction>>(
          context: context,
          builder: (context) => ColorPicker<ColorPickerToolbarAction>(
            value: value,
            suggested: settingsCubit.state.recentColors,
            secondaryActions: (close) => [
              OutlinedButton(
                onPressed: () => close(ColorPickerToolbarAction.delete),
                child: Text(AppLocalizations.of(context).delete),
              ),
            ],
          ),
        );
    if (response == null) return;
    _updatePalette(
      palette,
      changePaletteColor(
        index,
        value,
        response.action == .delete ? null : response.toSRGB(),
      ),
    );
    widget.onChanged(response.toSRGB());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<DocumentBloc>().state;
    if (state is! DocumentLoadSuccess) return const SizedBox.shrink();
    SRGBColor color = widget.color.withValues(a: 255);

    return FutureBuilder<PackItem<ColorPalette>?>(
      future: _colorPalette,
      builder: (context, snapshot) {
        if (snapshot.connectionState == .waiting) {
          return const SizedBox.shrink();
        }
        final selected = snapshot.data;
        final palette = selected?.item ?? ColorPalette();
        return Scrollbar(
          controller: _scrollController,
          child: Directionality(
            textDirection: .ltr,
            child: ListView(
              shrinkWrap: true,
              scrollDirection: .horizontal,
              controller: _scrollController,
              children: [
                if (widget.actions.isNotEmpty) ...[
                  ...widget.actions,
                  const VerticalDivider(),
                ],
                if (widget.strokeWidth != null &&
                    widget.onStrokeWidthChanged != null) ...[
                  Center(
                    child: SizedBox(
                      width: 180,
                      child: NumberInput(
                        value: widget.strokeWidth!,
                        min: 0,
                        step: 0.1,
                        fractionDigits: 1,
                        errorText: AppLocalizations.of(context).error,
                        onChanged: widget.onStrokeWidthChanged,
                      ),
                    ),
                  ),
                  const VerticalDivider(),
                ],
                if (!palette.colors.contains(color)) ...[
                  ColorButton.srgb(
                    color: widget.color,
                    selected: true,
                    onTap: () => _addColor(selected),
                  ),
                  const VerticalDivider(),
                ],
                if (selected != null) ...[
                  ...List.generate(palette.colors.length, (index) {
                    final value = palette.colors[index];

                    return ColorButton.srgb(
                      color: value,
                      selected: value == color,
                      onTap: () => widget.onChanged(value),
                      onSecondaryTap: () =>
                          _changeColor(selected, index, value),
                      onLongPress: () => _changeColor(selected, index, value),
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InkWell(
                      onTap: () => _addColor(selected),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      child: const AspectRatio(
                        aspectRatio: 1,
                        child: PhosphorIcon(PhosphorIconsLight.plus),
                      ),
                    ),
                  ),
                ],
                AspectRatio(
                  aspectRatio: 1,
                  child: IconButton(
                    onPressed: () async {
                      final result = await showDialog<PackItem<ColorPalette>>(
                        context: context,
                        builder: (context) => SelectPackAssetDialog(
                          storage: _palettes.storage,
                          selected: selected?.location,
                          getItems: (pack) => pack.getNamedPalettes(),
                        ),
                      );

                      if (result == null) return;
                      context.read<SettingsCubit>().changeSelectedPalette(
                        result.location,
                      );
                      setState(() {
                        _colorPalette = Future.value(result);
                      });
                    },
                    icon: const PhosphorIcon(PhosphorIconsLight.package),
                    tooltip: AppLocalizations.of(context).selectAsset,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
