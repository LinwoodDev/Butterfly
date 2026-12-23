import 'package:butterfly/widgets/color_field.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class TextureView extends StatefulWidget {
  final SurfaceTexture value;
  final ValueChanged<SurfaceTexture Function(SurfaceTexture)> onChanged;
  final bool scrollable;

  const TextureView({
    super.key,
    required this.value,
    required this.onChanged,
    this.scrollable = true,
  });

  @override
  State<TextureView> createState() => _TextureViewState();
}

class _TextureViewState extends State<TextureView> {
  int? currentExpansionOpened = -1;

  @override
  void didUpdateWidget(covariant TextureView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          final children = [
            [
              ColorField(
                value: widget.value.boxColor.withValues(a: 255),
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxColor: value.withValues(a: current.boxColor.a),
                  ),
                ),
                title: Text(LeapLocalizations.of(context).color),
              ),
              ExactSlider(
                value: widget.value.boxColor.a.toDouble(),
                header: Text(AppLocalizations.of(context).alpha),
                fractionDigits: 0,
                max: 255,
                sliderStep: 1,
                min: 0,
                defaultValue: 255,
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxColor: current.boxColor.withValues(a: value.toInt()),
                  ),
                ),
              ),
            ],
            [
              ColorField(
                value: widget.value.boxXColor.withValues(a: 255),
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxXColor: value.withValues(a: current.boxXColor.a),
                  ),
                ),
                title: Text(LeapLocalizations.of(context).color),
              ),
              ExactSlider(
                value: widget.value.boxXColor.a.toDouble(),
                header: Text(AppLocalizations.of(context).alpha),
                fractionDigits: 0,
                max: 255,
                sliderStep: 1,
                min: 0,
                defaultValue: 255,
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxXColor: current.boxXColor.withValues(a: value.toInt()),
                  ),
                ),
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxWidth: value),
                ),
                header: Text(AppLocalizations.of(context).width),
                value: widget.value.boxWidth,
                defaultValue: 0,
                min: 0,
                max: 500,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxXCount: value.round()),
                ),
                header: Text(AppLocalizations.of(context).count),
                value: widget.value.boxXCount.toDouble(),
                fractionDigits: 0,
                defaultValue: 1,
                min: 0,
                max: 20,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxXSpace: value),
                ),
                header: Text(AppLocalizations.of(context).space),
                value: widget.value.boxXSpace,
                defaultValue: 0,
                min: 0,
                max: 500,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxXStroke: value),
                ),
                header: Text(AppLocalizations.of(context).strokeWidth),
                value: widget.value.boxXStroke,
                defaultValue: 0.5,
                min: 0.1,
                max: 50,
                sliderStep: 1,
              ),
            ],
            [
              ColorField(
                value: widget.value.boxYColor.withValues(a: 255),
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxYColor: value.withValues(a: current.boxYColor.a),
                  ),
                ),
                title: Text(LeapLocalizations.of(context).color),
              ),
              ExactSlider(
                value: widget.value.boxYColor.a.toDouble(),
                header: Text(AppLocalizations.of(context).alpha),
                fractionDigits: 0,
                max: 255,
                sliderStep: 1,
                min: 0,
                defaultValue: 255,
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(
                    boxYColor: current.boxYColor.withValues(a: value.toInt()),
                  ),
                ),
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxHeight: value),
                ),
                header: Text(AppLocalizations.of(context).height),
                value: widget.value.boxHeight,
                defaultValue: 0,
                min: 0,
                max: 500,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxYCount: value.round()),
                ),
                header: Text(AppLocalizations.of(context).count),
                value: widget.value.boxYCount.toDouble(),
                defaultValue: 1,
                fractionDigits: 0,
                min: 0,
                max: 20,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxYSpace: value),
                ),
                header: Text(AppLocalizations.of(context).space),
                value: widget.value.boxYSpace,
                defaultValue: 0,
                min: 0,
                max: 500,
                sliderStep: 1,
              ),
              ExactSlider(
                onChanged: (value) => widget.onChanged(
                  (current) => current.copyWith(boxYStroke: value),
                ),
                header: Text(AppLocalizations.of(context).strokeWidth),
                value: widget.value.boxYStroke,
                defaultValue: 0.5,
                min: 0.1,
                max: 50,
                sliderStep: 1,
              ),
            ],
          ];
          final tabs = [
            HorizontalTab(
              label: Text(AppLocalizations.of(context).background),
              icon: const PhosphorIcon(PhosphorIconsLight.rectangle),
            ),
            HorizontalTab(
              label: Text(AppLocalizations.of(context).vertical),
              icon: const PhosphorIcon(PhosphorIconsLight.arrowsVertical),
            ),
            HorizontalTab(
              label: Text(AppLocalizations.of(context).horizontal),
              icon: const PhosphorIcon(PhosphorIconsLight.arrowsHorizontal),
            ),
          ];
          return Column(
            mainAxisSize: widget.scrollable ? MainAxisSize.max : .min,
            children: [
              TabBar.secondary(isScrollable: true, tabs: tabs),
              if (widget.scrollable)
                Expanded(
                  child: Material(
                    type: .transparency,
                    child: TabBarView(
                      children: children
                          .map((children) => ListView(children: children))
                          .toList(),
                    ),
                  ),
                )
              else
                Material(
                  type: .transparency,
                  child: AnimatedBuilder(
                    animation: tabController,
                    builder: (context, child) => Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .stretch,
                      children: children[tabController.index],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
