part of '../selection.dart';

class LabelElementSelection extends ElementSelection<PadElement> {
  LabelElementSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) {
    final element = selected.first.element as LabelElement;
    return [
      ...super.buildProperties(context),
      ExactSlider(
        header: Text(AppLocalizations.of(context).scale),
        min: 0.1,
        max: 15,
        sliderStep: 0.1,
        value: element.scale,
        defaultValue: 1,
        onChangeEnd: (value) => updateElements(
          context,
          elements
              .map(
                (e) => switch (e) {
                  TextElement e => e.copyWith(scale: value),
                  MarkdownElement e => e.copyWith(scale: value),
                  _ => e,
                },
              )
              .toList(),
        ),
      ),
      ConstraintView(
        initialConstraint: element.constraint,
        onChanged: (change) => updateElements(
          context,
          elements
              .map(
                (e) => switch (e) {
                  TextElement e => e.copyWith(constraint: change(e.constraint)),
                  MarkdownElement e => e.copyWith(
                    constraint: change(e.constraint),
                  ),
                  _ => e,
                },
              )
              .toList(),
        ),
      ),
    ];
  }

  @override
  Selection insert(element) {
    if (element is Renderer<LabelElement>) {
      return LabelElementSelection([
        ...selected,
        element as Renderer<PadElement>,
      ]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      filled ? PhosphorIconsFill.textT : PhosphorIconsLight.textT;

  @override
  String getLocalizedName(BuildContext context) =>
      AppLocalizations.of(context).label;
}
