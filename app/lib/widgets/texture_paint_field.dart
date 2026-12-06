import 'package:butterfly/api/open.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/helpers/color.dart';
import 'package:butterfly/helpers/point.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/color_field.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum _PaintKind { solid, gradient, image, svg }

enum _GradientKind { linear, radial }

class TexturePaintField extends StatelessWidget {
  final ElementPaint value;
  final Widget title;
  final ValueChanged<ElementPaint Function(ElementPaint)> onChanged;

  const TexturePaintField({
    super.key,
    required this.value,
    required this.title,
    required this.onChanged,
  });

  Future<void> _importImage(BuildContext context) async {
    final bloc = context.read<DocumentBloc>();
    final state = bloc.state;
    if (state is! DocumentLoaded) return;

    final (data, extension, _) = await importFile(context, [
      AssetFileType.image,
    ]);
    if (data == null) return;

    final (_, path) = state.data.importTexture(data, extension ?? 'png');
    bloc.add(AssetUpdated(path, data));

    onChanged(
      (current) => current is ImageElementPaint
          ? current.copyWith(source: path)
          : ElementPaint.image(
              source: path,
              tint: current.previewColor,
              blur: current.blur,
            ),
    );
  }

  Future<void> _importSvg(BuildContext context) async {
    final bloc = context.read<DocumentBloc>();
    final state = bloc.state;
    if (state is! DocumentLoaded) return;

    final (data, extension, _) = await importFile(context, [AssetFileType.svg]);
    if (data == null) return;

    final (_, path) = state.data.importTexture(data, extension ?? 'svg');
    bloc.add(AssetUpdated(path, data));

    onChanged(
      (current) => current is SvgElementPaint
          ? current.copyWith(source: path)
          : ElementPaint.svg(
              source: path,
              tint: current.previewColor,
              blur: current.blur,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final kind = switch (value) {
      ImageElementPaint() => _PaintKind.image,
      SvgElementPaint() => _PaintKind.svg,
      GradientElementPaint() => _PaintKind.gradient,
      _ => _PaintKind.solid,
    };

    Widget paintKindPicker({required bool expanded}) {
      return SegmentedButton<_PaintKind>(
        showSelectedIcon: false,
        expandedInsets: expanded ? EdgeInsets.zero : null,
        segments: [
          ButtonSegment(
            value: _PaintKind.solid,
            icon: const PhosphorIcon(PhosphorIconsLight.circle),
            tooltip: loc.solidColor,
          ),
          ButtonSegment(
            value: _PaintKind.image,
            icon: const PhosphorIcon(PhosphorIconsLight.image),
            tooltip: loc.image,
          ),
          ButtonSegment(
            value: _PaintKind.svg,
            icon: const PhosphorIcon(
              PhosphorIconsLight.fileSvg,
              textDirection: .ltr,
            ),
            tooltip: loc.svg,
          ),
          ButtonSegment(
            value: _PaintKind.gradient,
            icon: const PhosphorIcon(PhosphorIconsLight.gradient),
            tooltip: loc.gradient,
          ),
        ],
        selected: {kind},
        onSelectionChanged: (selection) {
          final selected = selection.first;
          final state = context.read<DocumentBloc>().state;
          final background =
              state.page?.backgrounds.firstOrNull?.defaultColor ??
              SRGBColor.white;
          onChanged((current) {
            final color = current.realColor ?? getDefaultColor(background);
            return switch (selected) {
              _PaintKind.solid => ElementPaint.solid(
                color: color,
                blur: current.blur,
              ),
              _PaintKind.gradient => switch (current) {
                GradientElementPaint() => current,
                _ => ElementPaint.gradient(
                  blur: current.blur,
                  gradient: ElementGradient.linear(
                    stops: [
                      ElementGradientStop(offset: 0, color: color),
                      ElementGradientStop(
                        offset: 1,
                        color: .white.withValues(a: color.a),
                      ),
                    ],
                  ),
                ),
              },
              _PaintKind.image => switch (current) {
                ImageElementPaint() => current,
                _ => ElementPaint.image(source: '', blur: current.blur),
              },
              _PaintKind.svg => switch (current) {
                SvgElementPaint() => current,
                _ => ElementPaint.svg(source: '', blur: current.blur),
              },
            };
          });
        },
      );
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 480;
            if (!compact) {
              return ListTile(
                leading: const PhosphorIcon(PhosphorIconsLight.paintBrush),
                title: title,
                trailing: paintKindPicker(expanded: false),
              );
            }

            return Column(
              children: [
                ListTile(
                  leading: const PhosphorIcon(PhosphorIconsLight.paintBrush),
                  title: title,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: paintKindPicker(expanded: true),
                ),
              ],
            );
          },
        ),

        if (value case GradientElementPaint(:final gradient))
          _GradientPaintEditor(
            value: gradient,
            onChanged: (change) => onChanged(
              (current) => current is GradientElementPaint
                  ? current.copyWith(gradient: change(current.gradient))
                  : current,
            ),
          )
        else
          ColorField(
            title: Text(
              kind == _PaintKind.solid
                  ? LeapLocalizations.of(context).color
                  : loc.tint,
            ),
            value: value.previewColor.withValues(a: 255),
            onChanged: (next) => onChanged(
              (current) => switch (current) {
                ImageElementPaint() => current.copyWith(
                  tint: next.withValues(a: current.tint.a),
                ),
                SvgElementPaint() => current.copyWith(
                  tint: next.withValues(a: current.tint.a),
                ),
                SolidElementPaint() => current.copyWith(
                  color: next.withValues(a: current.color.a),
                ),
                GradientElementPaint() => current,
              },
            ),
          ),

        ExactSlider(
          value: value.previewColor.a.toDouble(),
          header: Text(loc.alpha),
          fractionDigits: 0,
          max: 255,
          sliderStep: 1,
          min: 0,
          defaultValue: 255,
          onChangeEnd: (alpha) =>
              onChanged((current) => current.withAlpha(alpha.toInt())),
        ),
        ExactSlider(
          value: value.blur,
          header: Text(loc.blur),
          min: 0,
          max: 50,
          sliderStep: 1,
          defaultValue: 0,
          onChangeEnd: (blur) =>
              onChanged((current) => current.copyWith(blur: blur)),
        ),

        if (value case ImageElementPaint(:final source, :final scale)) ...[
          ListTile(
            leading: const PhosphorIcon(PhosphorIconsLight.imageSquare),
            title: Text(loc.image),
            subtitle: Text(source.isEmpty ? loc.noImageSelected : source),
            trailing: FilledButton.icon(
              icon: const PhosphorIcon(PhosphorIconsLight.uploadSimple),
              label: Text(loc.import),
              onPressed: () => _importImage(context),
            ),
          ),
          ExactSlider(
            value: scale,
            header: Text(loc.imageScale),
            min: 0.1,
            max: 8,
            sliderStep: 0.1,
            defaultValue: 1,
            onChangeEnd: (next) => onChanged(
              (current) => current is ImageElementPaint
                  ? current.copyWith(scale: next)
                  : current,
            ),
          ),
        ] else if (value case SvgElementPaint(:final source, :final scale)) ...[
          ListTile(
            leading: const PhosphorIcon(
              PhosphorIconsLight.fileSvg,
              textDirection: .ltr,
            ),
            title: Text(loc.svg),
            subtitle: Text(source.isEmpty ? loc.noSvgSelected : source),
            trailing: FilledButton.icon(
              icon: const PhosphorIcon(PhosphorIconsLight.uploadSimple),
              label: Text(loc.import),
              onPressed: () => _importSvg(context),
            ),
          ),
          ExactSlider(
            value: scale,
            header: Text(loc.svgScale),
            min: 0.1,
            max: 8,
            sliderStep: 0.1,
            defaultValue: 1,
            onChangeEnd: (next) => onChanged(
              (current) => current is SvgElementPaint
                  ? current.copyWith(scale: next)
                  : current,
            ),
          ),
        ],
      ],
    );
  }
}

class _GradientPaintEditor extends StatelessWidget {
  final ElementGradient value;
  final ValueChanged<ElementGradient Function(ElementGradient)> onChanged;

  const _GradientPaintEditor({required this.value, required this.onChanged});

  _GradientKind get kind => switch (value) {
    LinearElementGradient() => _GradientKind.linear,
    RadialElementGradient() => _GradientKind.radial,
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      children: [
        ListTile(
          leading: const PhosphorIcon(PhosphorIconsLight.gradient),
          title: Text(loc.gradientType),
          trailing: SegmentedButton<_GradientKind>(
            showSelectedIcon: false,
            selected: {kind},
            segments: [
              ButtonSegment(
                value: _GradientKind.linear,
                icon: const PhosphorIcon(PhosphorIconsLight.lineSegment),
                tooltip: loc.linear,
              ),
              ButtonSegment(
                value: _GradientKind.radial,
                icon: const PhosphorIcon(PhosphorIconsLight.circle),
                tooltip: loc.radial,
              ),
            ],
            onSelectionChanged: (selection) {
              final selected = selection.first;
              if (selected == kind) return;
              onChanged(
                (current) => switch (selected) {
                  _GradientKind.linear =>
                    current is LinearElementGradient
                        ? current
                        : ElementGradient.linear(stops: current.stops),
                  _GradientKind.radial =>
                    current is RadialElementGradient
                        ? current
                        : ElementGradient.radial(stops: current.stops),
                },
              );
            },
          ),
        ),

        switch (value) {
          LinearElementGradient() => _LinearGradientEditor(
            value: value as LinearElementGradient,
            onChanged: onChanged,
          ),
          RadialElementGradient() => _RadialGradientEditor(
            value: value as RadialElementGradient,
            onChanged: onChanged,
          ),
        },

        _GradientStopsEditor(
          stops: value.stops,
          onChanged: (change) => onChanged(
            (current) => current.copyWith(stops: change(current.stops)),
          ),
        ),
      ],
    );
  }
}

class _LinearGradientEditor extends StatelessWidget {
  final LinearElementGradient value;
  final ValueChanged<ElementGradient Function(ElementGradient)> onChanged;

  const _LinearGradientEditor({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      children: [
        OffsetListTile(
          title: Text(loc.start),
          value: value.start.toOffset(),
          onChanged: (next) => onChanged(
            (current) => current is LinearElementGradient
                ? current.copyWith(start: next.toPoint())
                : current,
          ),
        ),
        OffsetListTile(
          title: Text(loc.end),
          value: value.end.toOffset(),
          onChanged: (next) => onChanged(
            (current) => current is LinearElementGradient
                ? current.copyWith(end: next.toPoint())
                : current,
          ),
        ),
      ],
    );
  }
}

class _RadialGradientEditor extends StatelessWidget {
  final RadialElementGradient value;
  final ValueChanged<ElementGradient Function(ElementGradient)> onChanged;

  const _RadialGradientEditor({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final focal = value.focal;

    return Column(
      children: [
        OffsetListTile(
          title: Text(loc.center),
          value: value.center.toOffset(),
          onChanged: (next) => onChanged(
            (current) => current is RadialElementGradient
                ? current.copyWith(center: next.toPoint())
                : current,
          ),
        ),
        ExactSlider(
          value: value.radius,
          header: Text(loc.radius),
          min: 0,
          max: 2,
          sliderStep: 0.1,
          defaultValue: 0.5,
          onChangeEnd: (next) => onChanged(
            (current) => current is RadialElementGradient
                ? current.copyWith(radius: next)
                : current,
          ),
        ),
        SwitchListTile(
          secondary: const PhosphorIcon(PhosphorIconsLight.crosshair),
          title: Text(loc.focalPoint),
          subtitle: Text(loc.useOffCenterStartPoint),
          value: focal != null,
          onChanged: (enabled) {
            onChanged(
              (current) => current is RadialElementGradient
                  ? current.copyWith(
                      focal: enabled ? current.focal ?? current.center : null,
                      focalRadius: enabled ? current.focalRadius : 0,
                    )
                  : current,
            );
          },
        ),
        if (focal != null) ...[
          OffsetListTile(
            title: Text(loc.focal),
            value: focal.toOffset(),
            onChanged: (next) => onChanged(
              (current) => current is RadialElementGradient
                  ? current.copyWith(focal: next.toPoint())
                  : current,
            ),
          ),
          ExactSlider(
            value: value.focalRadius ?? 0,
            header: Text(loc.focalRadius),
            min: 0,
            max: 2,
            sliderStep: 0.1,
            defaultValue: 0,
            onChangeEnd: (next) => onChanged(
              (current) => current is RadialElementGradient
                  ? current.copyWith(focalRadius: next)
                  : current,
            ),
          ),
        ],
      ],
    );
  }
}

List<ElementGradientStop> _sortStops(List<ElementGradientStop> stops) {
  return [...stops]..sort((a, b) => a.offset.compareTo(b.offset));
}

double _findNewStopOffset(List<ElementGradientStop> stops) {
  if (stops.isEmpty) return 0.5;
  if (stops.length == 1) return 1;

  final sorted = _sortStops(stops);

  var bestOffset = 0.5;
  var bestGap = -1.0;

  for (var i = 0; i < sorted.length - 1; i++) {
    final left = sorted[i].offset;
    final right = sorted[i + 1].offset;
    final gap = right - left;

    if (gap > bestGap) {
      bestGap = gap;
      bestOffset = left + gap / 2;
    }
  }

  return bestOffset.clamp(0, 1);
}

class _GradientStopsEditor extends StatelessWidget {
  final List<ElementGradientStop> stops;
  final ValueChanged<
    List<ElementGradientStop> Function(List<ElementGradientStop>)
  >
  onChanged;

  const _GradientStopsEditor({required this.stops, required this.onChanged});

  List<ElementGradientStop> _effectiveStops(List<ElementGradientStop> stops) =>
      stops.isEmpty ? defaultGradientStops : stops;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = _effectiveStops(stops);

    return ExpansionTile(
      leading: const PhosphorIcon(PhosphorIconsLight.listBullets),
      title: Text(loc.colorStops),
      initiallyExpanded: true,
      children: [
        for (final indexed in items.indexed)
          _GradientStopField(
            index: indexed.$1,
            value: indexed.$2,
            canRemove: items.length > 2,
            onChanged: (change) => onChanged((current) {
              final copy = [..._effectiveStops(current)];
              if (indexed.$1 >= copy.length) return current;
              copy[indexed.$1] = change(copy[indexed.$1]);
              return _sortStops(copy);
            }),
            onRemove: () => onChanged((current) {
              if (current.length <= 2 || indexed.$1 >= current.length) {
                return current;
              }
              final copy = [...current]..removeAt(indexed.$1);
              return _sortStops(copy);
            }),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              icon: const PhosphorIcon(PhosphorIconsLight.plus),
              label: Text(loc.addStop),
              onPressed: () => onChanged((current) {
                final items = _effectiveStops(current);
                final nextOffset = _findNewStopOffset(items);
                final nextColor = items.isEmpty
                    ? SRGBColor.black
                    : items.last.color;

                return _sortStops([
                  ...items,
                  ElementGradientStop(offset: nextOffset, color: nextColor),
                ]);
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientStopField extends StatelessWidget {
  final int index;
  final ElementGradientStop value;
  final bool canRemove;
  final ValueChanged<ElementGradientStop Function(ElementGradientStop)>
  onChanged;
  final VoidCallback onRemove;

  const _GradientStopField({
    required this.index,
    required this.value,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return ExpansionTile(
      leading: const PhosphorIcon(PhosphorIconsLight.drop),
      title: Text('${loc.stop} ${index + 1}'),
      subtitle: Text('${(value.offset * 100).round()}%'),
      trailing: canRemove
          ? IconButton(
              icon: const PhosphorIcon(PhosphorIconsLight.trash),
              onPressed: onRemove,
            )
          : null,
      children: [
        ColorField(
          title: Text(LeapLocalizations.of(context).color),
          value: value.color.withValues(a: 255),
          onChanged: (next) {
            onChanged(
              (current) =>
                  current.copyWith(color: next.withValues(a: current.color.a)),
            );
          },
        ),
        ExactSlider(
          value: value.offset,
          header: Text(loc.offset),
          min: 0,
          max: 1,
          sliderStep: 0.1,
          defaultValue: index == 0 ? 0 : 1,
          onChangeEnd: (next) {
            onChanged((current) => current.copyWith(offset: next));
          },
        ),
        ExactSlider(
          value: value.color.a.toDouble(),
          header: Text(loc.alpha),
          fractionDigits: 0,
          min: 0,
          max: 255,
          sliderStep: 1,
          defaultValue: 255,
          onChangeEnd: (next) {
            onChanged(
              (current) => current.copyWith(
                color: current.color.withValues(a: next.toInt()),
              ),
            );
          },
        ),
      ],
    );
  }
}
