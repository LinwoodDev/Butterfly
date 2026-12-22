part of 'handler.dart';

class StampHandler extends PastingHandler<StampTool> {
  Rect rect = .zero;
  List<Renderer<PadElement>>? _elements;
  StampHandler(super.data);

  @override
  bool canReuse(StampTool next) => data.component == next.component;

  @override
  Future<void> preparePaste(EventContext context) async {
    final state = context.getState();
    if (state == null) return;
    await _loadComponent(
      context.getEditorController().transformCubit,
      state.data,
      state.assetService,
      state.page,
    );
  }

  ButterflyComponent? getComponent() => data.component?.item;

  Future<void> _loadComponent(
    TransformCubit transformCubit,
    NoteData document,
    AssetService assetService,
    DocumentPage page,
  ) async {
    final component = getComponent();
    if (component == null) return;
    final elements = _elements = await Future.wait(
      component.elements.map(Renderer.fromInstance).map((e) async {
        await e.setup(transformCubit, document, assetService, page);
        return e;
      }),
    );
    rect =
        elements
            .map((e) => e.expandedRect ?? e.rect)
            .nonNulls
            .fold<Rect?>(
              null,
              (value, element) => value?.expandToInclude(element) ?? element,
            ) ??
        Rect.zero;
  }

  @override
  PreferredSizeWidget getToolbar(DocumentBloc bloc) => ComponentsToolbarView(
    component: data.component,
    onChanged: (value) {
      final state = bloc.state;
      if (state is! DocumentLoaded) return;
      bloc.add(ToolsChanged([data.copyWith(component: value)]));
    },
  );
  @override
  MouseCursor get cursor => SystemMouseCursors.click;
  @override
  bool get showHoverPreview => true;
  @override
  bool get shouldNormalize => false;

  @visibleForTesting
  static (double, double) calculateScale(Rect sourceRect, Rect targetRect) {
    if (sourceRect.isEmpty ||
        (targetRect.width.abs() < precisionErrorTolerance &&
            targetRect.height.abs() < precisionErrorTolerance)) {
      return (1, 1);
    }
    return (
      targetRect.width / sourceRect.width,
      targetRect.height / sourceRect.height,
    );
  }

  @override
  List<PadElement> transformElements(
    Rect rect,
    String collection,
    EditorController cubit,
  ) {
    final elements = _elements;
    if (elements == null || elements.isEmpty) return [];

    final sourceRect = this.rect;
    final (scaleX, scaleY) = calculateScale(sourceRect, rect);

    Offset applyScaleAndTranslate(Offset original) {
      final relative = original - sourceRect.topLeft;
      return Offset(relative.dx * scaleX, relative.dy * scaleY) + rect.topLeft;
    }

    return elements
        .map((renderer) {
          // Map every element's pivot through the same group transform. Stroke
          // padding and existing rotation must not shift individual elements.
          final center = (renderer.rect ?? Rect.zero).center;
          return renderer
                  .transform(
                    center: applyScaleAndTranslate(center),
                    scaleX: scaleX,
                    scaleY: scaleY,
                    relative: true,
                  )
                  ?.element ??
              renderer.element;
        })
        .map((element) => element.copyWith(id: createUniqueId()))
        .toList();
  }
}
