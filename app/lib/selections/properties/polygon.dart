part of '../selection.dart';

class PolygonPropertySelection extends PropertySelection<PolygonProperty> {
  PolygonPropertySelection();

  @override
  List<Widget> build(
    BuildContext context,
    PolygonProperty property,
    ValueChanged<PolygonProperty Function(PolygonProperty)> onChanged,
  ) => [
    ExactSlider(
      header: Text(AppLocalizations.of(context).strokeWidth),
      value: property.strokeWidth,
      min: 0.1,
      max: 70,
      sliderStep: 1,
      defaultValue: 5,
      onChangeEnd: (value) =>
          onChanged((current) => current.copyWith(strokeWidth: value)),
    ),
    TexturePaintField(
      value: property.paint,
      title: Text(LeapLocalizations.of(context).color),
      onChanged: (change) => onChanged(
        (current) => current.copyWith(paint: change(current.paint)),
      ),
    ),
    TexturePaintField(
      value: property.fillPaint,
      title: Text(AppLocalizations.of(context).fill),
      onChanged: (change) => onChanged(
        (current) => current.copyWith(fillPaint: change(current.fillPaint)),
      ),
    ),
  ];
}
