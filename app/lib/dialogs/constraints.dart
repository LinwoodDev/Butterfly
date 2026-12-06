import 'package:butterfly/visualizer/element.dart';
import 'package:butterfly/helpers/number.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ConstraintsView extends StatefulWidget {
  final ElementConstraints? initialConstraints;
  final bool enableScaled;
  final ValueChanged<ElementConstraints? Function(ElementConstraints?)>
  onChanged;
  const ConstraintsView({
    super.key,
    this.enableScaled = true,
    this.initialConstraints,
    required this.onChanged,
  });

  @override
  State<ConstraintsView> createState() => _ConstraintsViewState();
}

class _ConstraintsViewState extends State<ConstraintsView> {
  late ElementConstraints? constraints;
  bool opened = false;

  @override
  void initState() {
    super.initState();
    constraints = widget.initialConstraints;
  }

  void _onChanged(ElementConstraints? Function(ElementConstraints?) change) {
    setState(() {
      constraints = change(constraints);
    });
    widget.onChanged(change);
  }

  @override
  Widget build(BuildContext context) {
    Widget? content = switch (constraints) {
      ScaledElementConstraints e => _ScaledConstraintsContent(
        constraints: e,
        onChanged: _onChanged,
      ),
      FixedElementConstraints e => _FixedConstraintsContent(
        constraints: e,
        onChanged: _onChanged,
      ),
      DynamicElementConstraints e => _DynamicConstraintsContent(
        constraints: e,
        onChanged: _onChanged,
      ),
      _ => null,
    };
    final all = Map.fromEntries(
      [
        const FixedElementConstraints(0, 0),
        const ScaledElementConstraints(scaleX: 1, scaleY: 1),
        const DynamicElementConstraints(),
      ].map((e) => MapEntry(e.getLocalizedName(context), e)),
    );
    return ExpansionPanelList(
      expansionCallback: (panelIndex, isExpanded) => setState(() {
        opened = isExpanded;
      }),
      children: [
        ExpansionPanel(
          isExpanded: opened,
          canTapOnHeader: true,
          headerBuilder: (context, isExpanded) => Wrap(
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context).constraints),
                leading: const PhosphorIcon(PhosphorIconsLight.selection),
                trailing: DropdownMenu<String>(
                  dropdownMenuEntries: all.entries
                      .map((e) => DropdownMenuEntry(value: e.key, label: e.key))
                      .toList(),
                  initialSelection: constraints.getLocalizedName(context),
                  onSelected: (value) {
                    final constraint = all[value];
                    if (constraint != null) {
                      _onChanged((_) => constraint);
                    }
                  },
                ),
              ),
            ],
          ),
          body: content ?? Container(),
        ),
      ],
    );
  }
}

class _FixedConstraintsContent extends StatelessWidget {
  final FixedElementConstraints constraints;
  final ValueChanged<ElementConstraints? Function(ElementConstraints?)>
  onChanged;
  const _FixedConstraintsContent({
    required this.constraints,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        TextFormField(
          decoration: InputDecoration(
            filled: true,
            labelText: AppLocalizations.of(context).width,
          ),
          keyboardType: TextInputType.number,
          onFieldSubmitted: (value) {
            final parsed = parseDoubleInput(value);
            if (parsed == null) return;
            onChanged(
              (current) => current is FixedElementConstraints
                  ? current.copyWith(width: parsed)
                  : current,
            );
          },
          initialValue: constraints.width.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            filled: true,
            labelText: AppLocalizations.of(context).height,
          ),
          keyboardType: TextInputType.number,
          onFieldSubmitted: (value) {
            final parsed = parseDoubleInput(value);
            if (parsed == null) return;
            onChanged(
              (current) => current is FixedElementConstraints
                  ? current.copyWith(height: parsed)
                  : current,
            );
          },
          initialValue: constraints.height.toStringAsFixed(2),
        ),
      ],
    );
  }
}

class _ScaledConstraintsContent extends StatelessWidget {
  final ScaledElementConstraints constraints;
  final ValueChanged<ElementConstraints? Function(ElementConstraints?)>
  onChanged;
  const _ScaledConstraintsContent({
    required this.constraints,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        ExactSlider(
          header: const Text('X'),
          min: 0,
          max: 10,
          sliderStep: 0.1,
          defaultValue: 1,
          value: constraints.scaleX,
          onChangeEnd: (value) => onChanged(
            (current) => current is ScaledElementConstraints
                ? current.copyWith(scaleX: value)
                : current,
          ),
        ),
        ExactSlider(
          header: const Text('Y'),
          min: 0,
          max: 10,
          sliderStep: 0.1,
          defaultValue: 1,
          value: constraints.scaleY,
          onChangeEnd: (value) => onChanged(
            (current) => current is ScaledElementConstraints
                ? current.copyWith(scaleY: value)
                : current,
          ),
        ),
      ],
    );
  }
}

class _DynamicConstraintsContent extends StatelessWidget {
  final DynamicElementConstraints constraints;
  final ValueChanged<ElementConstraints? Function(ElementConstraints?)>
  onChanged;
  const _DynamicConstraintsContent({
    required this.constraints,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        TextFormField(
          decoration: InputDecoration(
            filled: true,
            labelText: AppLocalizations.of(context).width,
          ),
          keyboardType: TextInputType.number,
          onFieldSubmitted: (value) {
            final parsed = parseDoubleInput(value);
            if (parsed == null) return;
            onChanged(
              (current) => current is DynamicElementConstraints
                  ? current.copyWith(width: parsed)
                  : current,
            );
          },
          initialValue: constraints.width.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            filled: true,
            labelText: AppLocalizations.of(context).height,
          ),
          keyboardType: TextInputType.number,
          onFieldSubmitted: (value) {
            final parsed = parseDoubleInput(value);
            if (parsed == null) return;
            onChanged(
              (current) => current is DynamicElementConstraints
                  ? current.copyWith(height: parsed)
                  : current,
            );
          },
          initialValue: constraints.height.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: InputDecoration(
            filled: true,
            labelText: AppLocalizations.of(context).aspectRatio,
          ),
          keyboardType: TextInputType.number,
          onFieldSubmitted: (value) {
            final parsed = parseDoubleInput(value);
            if (parsed == null) return;
            onChanged(
              (current) => current is DynamicElementConstraints
                  ? current.copyWith(aspectRatio: parsed)
                  : current,
            );
          },
          initialValue: constraints.aspectRatio.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: constraints.includeArea,
          onChanged: (value) {
            onChanged(
              (current) => current is DynamicElementConstraints && value != null
                  ? current.copyWith(includeArea: value)
                  : current,
            );
          },
          title: Text(AppLocalizations.of(context).includeArea),
        ),
      ],
    );
  }
}

class ConstraintView extends StatefulWidget {
  final ElementConstraint initialConstraint;
  final ValueChanged<ElementConstraint Function(ElementConstraint)> onChanged;
  const ConstraintView({
    super.key,
    required this.initialConstraint,
    required this.onChanged,
  });

  @override
  State<ConstraintView> createState() => _ConstraintViewState();
}

class _ConstraintViewState extends State<ConstraintView> {
  late ElementConstraint constraint;

  @override
  void initState() {
    super.initState();
    constraint = widget.initialConstraint;
  }

  void _onChanged(ElementConstraint Function(ElementConstraint) change) {
    setState(() {
      constraint = change(constraint);
    });
    widget.onChanged(change);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: .min,
        children: [
          Text(
            AppLocalizations.of(context).constraint,
            style: TextTheme.of(context).titleLarge,
          ),
          const Divider(),
          ListView(
            shrinkWrap: true,
            children: [
              TextFormField(
                decoration: InputDecoration(
                  filled: true,
                  labelText: AppLocalizations.of(context).size,
                ),
                keyboardType: TextInputType.number,
                onFieldSubmitted: (value) {
                  final parsed = parseDoubleInput(value);
                  if (parsed == null) return;
                  _onChanged((current) => current.copyWith(size: parsed));
                },
                initialValue: constraint.size.toStringAsFixed(2),
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration: InputDecoration(
                  filled: true,
                  labelText: AppLocalizations.of(context).length,
                ),
                keyboardType: TextInputType.number,
                onFieldSubmitted: (value) {
                  final parsed = parseDoubleInput(value);
                  if (parsed == null) return;
                  _onChanged((current) => current.copyWith(length: parsed));
                },
                initialValue: constraint.length.toStringAsFixed(2),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: constraint.includeArea,
                onChanged: (value) {
                  _onChanged(
                    (current) => value == null
                        ? current
                        : current.copyWith(includeArea: value),
                  );
                },
                title: Text(AppLocalizations.of(context).includeArea),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
