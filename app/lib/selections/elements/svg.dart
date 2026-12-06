part of '../selection.dart';

class SvgElementSelection extends ElementSelection<SvgElement> {
  SvgElementSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) {
    final element = selected.first.element;
    return [
      ...super.buildProperties(context),
      ConstraintsView(
        enableScaled: true,
        initialConstraints: element.constraints,
        onChanged: (change) => updateElements(
          context,
          elements
              .map((e) => e.copyWith(constraints: change(e.constraints)))
              .toList(),
        ),
      ),
    ];
  }

  @override
  Selection insert(element) {
    if (element is Renderer<SvgElement>) {
      return SvgElementSelection([...selected, element]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      filled ? PhosphorIconsFill.fileSvg : PhosphorIconsLight.fileSvg;

  @override
  String getLocalizedName(BuildContext context) =>
      AppLocalizations.of(context).svg;
}
