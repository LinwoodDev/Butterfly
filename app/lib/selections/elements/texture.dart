part of '../selection.dart';

class TextureElementSelection extends ElementSelection<TextureElement> {
  TextureElementSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) => [
    ...super.buildProperties(context),
    ...TexturePropertySelection().build(
      context,
      selected.first.element.texture,
      (change) => updateElements(
        context,
        elements.map((e) => e.copyWith(texture: change(e.texture))).toList(),
      ),
    ),
  ];

  @override
  Selection insert(dynamic element) {
    if (element is Renderer<TextureElement>) {
      return TextureElementSelection([...selected, element]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      selected.first.element.icon(filled: filled);

  @override
  String getLocalizedName(BuildContext context) =>
      selected.first.element.getLocalizedName(context);
}
