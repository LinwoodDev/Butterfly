part of '../selection.dart';

class TextureToolSelection extends ToolSelection<TextureTool> {
  TextureToolSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) => [
    ...super.buildProperties(context),
    ...TexturePropertySelection().build(
      context,
      selected.first.texture,
      (change) => update(
        context,
        selected.map((e) => e.copyWith(texture: change(e.texture))).toList(),
      ),
    ),
  ];

  @override
  Selection insert(dynamic element) {
    if (element is TextureTool) {
      return TextureToolSelection([...selected, element]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      selected.first.icon(filled: filled);
}
