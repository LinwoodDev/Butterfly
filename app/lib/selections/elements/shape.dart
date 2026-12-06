part of '../selection.dart';

class ShapeElementSelection extends ElementSelection<ShapeElement> {
  ShapeElementSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) {
    final property = selected.first.element.property;
    void updateProperty(ShapeProperty Function(ShapeProperty) change) =>
        updateElements(
          context,
          elements
              .map((e) => e.copyWith(property: change(e.property)))
              .toList(),
        );
    return [
      ...super.buildProperties(context),
      TexturePaintField(
        title: Text(LeapLocalizations.of(context).color),
        value: property.paint,
        onChanged: (change) => updateProperty(
          (current) => current.copyWith(paint: change(current.paint)),
        ),
      ),
      ExactSlider(
        header: Text(AppLocalizations.of(context).strokeWidth),
        value: property.strokeWidth,
        min: 0,
        max: 70,
        sliderStep: 1,
        defaultValue: 5,
        onChangeEnd: (value) =>
            updateProperty((current) => current.copyWith(strokeWidth: value)),
      ),
      _StrokeStyleSection(
        property: property,
        onPropertyChanged: updateProperty,
        showDisabledLengths: true,
      ),
      ShapeView(
        shape: property.shape,
        onChanged: (change) => updateProperty(
          (current) => current.copyWith(shape: change(current.shape)),
        ),
      ),
    ];
  }

  @override
  Selection insert(element) {
    if (element is Renderer<ShapeElement>) {
      return ShapeElementSelection([...selected, element]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      selected.first.element.property.shape.icon(filled: filled);

  @override
  String getLocalizedName(BuildContext context) =>
      AppLocalizations.of(context).shape;
}
