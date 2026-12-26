part of '../selection.dart';

class ShapeToolSelection extends ToolSelection<ShapeTool> {
  ShapeToolSelection(super.selected);

  @override
  List<Widget> buildProperties(BuildContext context) {
    final tool = selected.first;
    final property = tool.property;
    void updateProperty(ShapeProperty Function(ShapeProperty) change) => update(
      context,
      selected.map((e) => e.copyWith(property: change(e.property))).toList(),
    );
    return [
      ...super.buildProperties(context),
      CheckboxListTile(
        value: tool.drawFromCenter,
        title: Text(AppLocalizations.of(context).center),
        onChanged: (value) => update(
          context,
          selected
              .map(
                (e) => e.copyWith(drawFromCenter: value ?? tool.drawFromCenter),
              )
              .toList(),
        ),
      ),
      CheckboxListTile(
        value: tool.constrain,
        title: Text(AppLocalizations.of(context).constraint),
        onChanged: (value) => update(
          context,
          selected
              .map((e) => e.copyWith(constrain: value ?? tool.constrain))
              .toList(),
        ),
      ),
      ExactSlider(
        header: Text(AppLocalizations.of(context).width),
        value: tool.constrainedWidth,
        min: 0,
        max: 500,
        sliderStep: 1,
        defaultValue: 0,
        onChangeEnd: (value) => update(
          context,
          selected.map((e) => e.copyWith(constrainedWidth: value)).toList(),
        ),
      ),
      ExactSlider(
        header: Text(AppLocalizations.of(context).height),
        value: tool.constrainedHeight,
        min: 0,
        max: 500,
        sliderStep: 1,
        defaultValue: 0,
        onChangeEnd: (value) => update(
          context,
          selected.map((e) => e.copyWith(constrainedHeight: value)).toList(),
        ),
      ),
      ExactSlider(
        header: Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).aspectRatio,
                textAlign: .center,
              ),
            ),
            MenuAnchor(
              builder: defaultMenuButton(
                tooltip: AppLocalizations.of(context).aspectRatio,
              ),
              menuChildren: AspectRatioPreset.values
                  .map(
                    (e) => MenuItemButton(
                      child: Text(e.getLocalizedName(context)),
                      onPressed: () => update(
                        context,
                        selected
                            .map(
                              (c) =>
                                  c.copyWith(constrainedAspectRatio: e.ratio),
                            )
                            .toList(),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(width: 4),
          ],
        ),
        value: tool.constrainedAspectRatio,
        min: 0,
        max: 10,
        sliderStep: 0.1,
        defaultValue: 0,
        onChangeEnd: (value) => update(
          context,
          selected
              .map((e) => e.copyWith(constrainedAspectRatio: value))
              .toList(),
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
      ),
      TexturePaintField(
        value: property.paint,
        onChanged: (change) => updateProperty(
          (current) => current.copyWith(paint: change(current.paint)),
        ),
        title: Text(LeapLocalizations.of(context).color),
      ),
      ShapeView(
        shape: property.shape,
        onChanged: (change) => updateProperty(
          (current) => current.copyWith(shape: change(current.shape)),
        ),
      ),
      const SizedBox(height: 16),
      CheckboxListTile(
        value: tool.zoomDependent,
        title: Text(AppLocalizations.of(context).zoomDependent),
        onChanged: (value) => update(
          context,
          selected
              .map(
                (e) => e.copyWith(zoomDependent: value ?? tool.zoomDependent),
              )
              .toList(),
        ),
      ),
    ];
  }

  @override
  Selection insert(dynamic element) {
    if (element is ShapeTool) {
      return ShapeToolSelection([...selected, element]);
    }
    return super.insert(element);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      selected.first.property.shape.icon(filled: filled);
}

class ShapeView extends StatefulWidget {
  final PathShape shape;
  final ValueChanged<PathShape Function(PathShape)> onChanged;
  const ShapeView({super.key, required this.shape, required this.onChanged});

  @override
  State<ShapeView> createState() => _ShapeViewState();
}

class _ShapeViewState extends State<ShapeView> {
  late PathShape _currentShape;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _currentShape = widget.shape;
  }

  @override
  void didUpdateWidget(covariant ShapeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shape != oldWidget.shape) {
      _currentShape = widget.shape;
    }
  }

  void _onShapeChanged(PathShape Function(PathShape) change) {
    setState(() {
      _currentShape = change(_currentShape);
    });
    widget.onChanged(change);
  }

  Widget _buildShapeView() {
    final current = _currentShape;
    if (current
        case CircleShape(:final fillPaint) || TriangleShape(:final fillPaint)) {
      return _ShapeFillField(paint: fillPaint, onChanged: _onShapeChanged);
    }
    if (current is RectangleShape) {
      return _RectangleShapeView(shape: current, onChanged: _onShapeChanged);
    }

    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    Widget shapeView = _buildShapeView();

    final shapes = Map.fromEntries(
      [
        PathShape.circle,
        PathShape.rectangle,
        PathShape.line,
        PathShape.triangle,
      ].map((e) => e()).map((e) => MapEntry(e.getLocalizedName(context), e)),
    );

    return ExpansionPanelList(
      expansionCallback: (index, isExpanded) {
        setState(() {
          _expanded = isExpanded;
        });
      },
      children: [
        ExpansionPanel(
          isExpanded: _expanded,
          canTapOnHeader: true,
          headerBuilder: (context, expanded) => ListTile(
            title: Text(AppLocalizations.of(context).shape),
            trailing: DropdownMenu<String>(
              key: ValueKey(_currentShape.runtimeType),
              initialSelection: _currentShape.getLocalizedName(context),
              dropdownMenuEntries: shapes.entries
                  .map(
                    (e) => DropdownMenuEntry(
                      label: e.key,
                      value: e.key,
                      leadingIcon: Icon(e.value.icon()),
                    ),
                  )
                  .toList(),
              onSelected: (value) {
                final shape = shapes[value];
                if (shape != null) {
                  _onShapeChanged(
                    (current) => _changeShapeType(current, shape),
                  );
                }
              },
            ),
          ),
          body: shapeView,
        ),
      ],
    );
  }
}

PathShape _changeShapeType(PathShape current, PathShape target) {
  if (current.runtimeType == target.runtimeType) return current;
  return switch (current) {
    CircleShape(:final fillPaint) ||
    RectangleShape(:final fillPaint) ||
    TriangleShape(
      :final fillPaint,
    ) => _changeShapeFill(target, (_) => fillPaint),
    LineShape() => target,
  };
}

PathShape _changeShapeFill(
  PathShape shape,
  ElementPaint Function(ElementPaint) change,
) => switch (shape) {
  CircleShape() => shape.copyWith(fillPaint: change(shape.fillPaint)),
  TriangleShape() => shape.copyWith(fillPaint: change(shape.fillPaint)),
  RectangleShape() => shape.copyWith(fillPaint: change(shape.fillPaint)),
  LineShape() => shape,
};

class _ShapeFillField extends StatelessWidget {
  final ElementPaint paint;
  final ValueChanged<PathShape Function(PathShape)> onChanged;

  const _ShapeFillField({required this.paint, required this.onChanged});

  @override
  Widget build(BuildContext context) => TexturePaintField(
    value: paint,
    title: Text(AppLocalizations.of(context).fill),
    onChanged: (change) =>
        onChanged((current) => _changeShapeFill(current, change)),
  );
}

class _RectangleShapeView extends StatefulWidget {
  final RectangleShape shape;
  final ValueChanged<PathShape Function(PathShape)> onChanged;
  const _RectangleShapeView({required this.shape, required this.onChanged});

  @override
  State<_RectangleShapeView> createState() => _RectangleShapeViewState();
}

class _RectangleShapeViewState extends State<_RectangleShapeView> {
  bool _cornerExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ShapeFillField(
          paint: widget.shape.fillPaint,
          onChanged: widget.onChanged,
        ),
        ExpansionPanelList(
          expansionCallback: (index, isExpanded) {
            setState(() {
              _cornerExpanded = isExpanded;
            });
          },
          children: [
            ExpansionPanel(
              headerBuilder: (context, isExpanded) => ListTile(
                title: Text(AppLocalizations.of(context).cornerRadius),
              ),
              canTapOnHeader: true,
              isExpanded: _cornerExpanded,
              body: Column(
                children: [
                  ExactSlider(
                    defaultValue: 0,
                    min: 0,
                    max: 100,
                    sliderStep: 1,
                    value: widget.shape.topLeftCornerRadius,
                    header: Text(AppLocalizations.of(context).topLeft),
                    onChangeEnd: (value) => widget.onChanged(
                      (current) => current is RectangleShape
                          ? current.copyWith(topLeftCornerRadius: value)
                          : current,
                    ),
                  ),
                  ExactSlider(
                    defaultValue: 0,
                    min: 0,
                    max: 100,
                    sliderStep: 1,
                    value: widget.shape.topRightCornerRadius,
                    header: Text(AppLocalizations.of(context).topRight),
                    onChangeEnd: (value) => widget.onChanged(
                      (current) => current is RectangleShape
                          ? current.copyWith(topRightCornerRadius: value)
                          : current,
                    ),
                  ),
                  ExactSlider(
                    defaultValue: 0,
                    min: 0,
                    max: 100,
                    sliderStep: 1,
                    value: widget.shape.bottomLeftCornerRadius,
                    header: Text(AppLocalizations.of(context).bottomLeft),
                    onChangeEnd: (value) => widget.onChanged(
                      (current) => current is RectangleShape
                          ? current.copyWith(bottomLeftCornerRadius: value)
                          : current,
                    ),
                  ),
                  ExactSlider(
                    defaultValue: 0,
                    min: 0,
                    max: 100,
                    sliderStep: 1,
                    value: widget.shape.bottomRightCornerRadius,
                    header: Text(AppLocalizations.of(context).bottomRight),
                    onChangeEnd: (value) => widget.onChanged(
                      (current) => current is RectangleShape
                          ? current.copyWith(bottomRightCornerRadius: value)
                          : current,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StrokeStyleSection extends StatefulWidget {
  final ShapeProperty property;
  final ValueChanged<ShapeProperty Function(ShapeProperty)> onPropertyChanged;
  final bool showDisabledLengths;

  const _StrokeStyleSection({
    required this.property,
    required this.onPropertyChanged,
    this.showDisabledLengths = false,
  });

  @override
  State<_StrokeStyleSection> createState() => _StrokeStyleSectionState();
}

class _StrokeStyleSectionState extends State<_StrokeStyleSection> {
  bool _advancedExpanded = false;

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final isStyled = property.strokeStyle != .solid;

    return ExpansionPanelList(
      expansionCallback: (index, isExpanded) {
        setState(() {
          _advancedExpanded = isExpanded;
        });
      },
      children: [
        ExpansionPanel(
          canTapOnHeader: true,
          isExpanded: _advancedExpanded,
          headerBuilder: (context, isExpanded) => ListTile(
            title: Text(AppLocalizations.of(context).strokeStyle),
            trailing: DropdownMenu<StrokeStyle>(
              initialSelection: property.strokeStyle,
              dropdownMenuEntries: StrokeStyle.values
                  .map(
                    (e) => DropdownMenuEntry(
                      label: e.getLocalizedName(context),
                      value: e,
                      leadingIcon: Icon(e.icon()),
                    ),
                  )
                  .toList(),
              onSelected: (value) => widget.onPropertyChanged(
                (current) =>
                    current.copyWith(strokeStyle: value ?? StrokeStyle.solid),
              ),
            ),
          ),
          body: Column(
            children: isStyled || widget.showDisabledLengths
                ? [
                    ExactSlider(
                      header: Text(AppLocalizations.of(context).dashLength),
                      value: property.dashMultiplier,
                      min: 0.1,
                      max: 5,
                      sliderStep: 0.1,
                      defaultValue: 1,
                      onChangeEnd: isStyled
                          ? (value) => widget.onPropertyChanged(
                              (current) =>
                                  current.copyWith(dashMultiplier: value),
                            )
                          : null,
                    ),
                    ExactSlider(
                      header: Text(AppLocalizations.of(context).gapLength),
                      value: property.gapMultiplier,
                      min: 0.1,
                      max: 5,
                      sliderStep: 0.1,
                      defaultValue: 1,
                      onChangeEnd: isStyled
                          ? (value) => widget.onPropertyChanged(
                              (current) =>
                                  current.copyWith(gapMultiplier: value),
                            )
                          : null,
                    ),
                  ]
                : [],
          ),
        ),
      ],
    );
  }
}
