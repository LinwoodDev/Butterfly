part of 'handler.dart';

Future<void> editPdfPage(
  BuildContext context,
  DocumentBloc bloc,
  PdfElement pdf, {
  String? selectedKey,
  Offset? at,
}) async {
  final state = bloc.state;
  if (state is! DocumentLoadSuccess || bloc.embedding?.editable == false) {
    return;
  }
  final controller = bloc.editorController;
  final previous = controller.toolCubit.getHandler();
  final handler = PdfPageHandler(bloc);
  final host = Navigator.of(context).context;
  final renderer = controller.rendererCubit.getRenderer(pdf);
  if (renderer is! PdfRenderer ||
      !await handler._activate(renderer, selectedKey)) {
    if (host.mounted) {
      ScaffoldMessenger.maybeOf(host)?.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(host).pdfEditFailed)),
      );
    }
    return;
  }
  if (at != null) {
    await handler._select(
      renderer.pagePoint(at, handler._annotations.geometry),
    );
  }
  if (!host.mounted ||
      bloc.isClosed ||
      bloc.state.pageName != state.pageName ||
      controller.toolCubit.getHandler() != previous) {
    return;
  }
  controller.toolCubit.fetchHandler<SelectHandler>()?.clearSelection(bloc);
  controller.toolCubit.resetSelection();
  await controller.toolCubit.changeTemporaryHandler(
    host,
    controller,
    handler.data,
    handler: handler,
    bloc: bloc,
  );
}

enum _PdfTool { select, pen, comment }

class PdfPageHandler extends Handler<SelectTool> {
  final DocumentBloc bloc;
  PdfPageHandler(this.bloc) : super(SelectTool());

  var _tool = _PdfTool.select;
  var _penColor = SRGBColor.black;
  var _highlightColor = const SRGBColor(0xffffff00);
  bool _pickingColor = false;
  double _penWidth = 2;
  bool get _drawing => _tool == _PdfTool.pen;
  PdfRenderer? _target;
  String? _activeId;
  late PdfAnnotations _annotations;
  List<PdfMark> _marks = [];
  PdfMark? _selected;
  PdfPageTextRange? _range;
  int? _anchor;

  Offset? _lastTap;

  Future<void> _select(Offset at, {String? after}) async {
    _lastTap = at;
    _range = null;
    final hits = _marks.reversed
        .where((m) => _annotations.hitTest(m, at))
        .toList();
    final index = hits.indexWhere((m) => m.key == after);
    _selected = hits.elementAtOrNull(index + 1);
    if (_selected != null) return;
    try {
      final text = await _annotations.text;
      final index = _annotations.characterAt(text, at);
      if (index == null || _closed) return;
      _anchor = index;
      final word = RegExp(r'\S+', unicode: true)
          .allMatches(text.fullText)
          .firstWhereOrNull((m) => m.start <= index && m.end > index);
      _range = word == null
          ? null
          : text.getRangeFromAB(word.start, word.end - 1);
    } catch (e, trace) {
      talker.error('Could not select PDF text', e, trace);
    }
  }

  bool get _canCopy =>
      _annotations.page.document.permissions?.allowsCopying != false;

  void _copy() {
    final range = _range;
    if (range != null && _canCopy) {
      Clipboard.setData(ClipboardData(text: range.text));
    }
  }

  @override
  Map<Type, Action<Intent>> getActions(BuildContext context) => {
    ...super.getActions(context),
    CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
      onInvoke: (_) {
        _copy();
        return null;
      },
    ),
  };
  final _stroke = <Offset>[];
  Offset _drag = Offset.zero;
  // Retain rapid consecutive strokes until the bloc applies the last edit.
  final _pending = <String, PdfElement>{};
  int? _pointer;
  bool _closed = false;
  Rect get _page => Rect.fromLTWH(
    0,
    0,
    _annotations.geometry.width,
    _annotations.geometry.height,
  );

  Future<bool> _activate(PdfRenderer target, [String? key]) async {
    final state = bloc.state;
    final pdf = target.element;
    if (state is! DocumentLoadSuccess ||
        pdf.id == null ||
        target.rect.isEmpty) {
      return false;
    }
    try {
      if (_target?.element.source != pdf.source ||
          _target?.element.page != pdf.page) {
        final doc = await state.assetService.getPdfDocument(
          pdf.source,
          state.data,
        );
        if (doc == null) throw StateError('Missing PDF');
        _annotations = await PdfAnnotations.read(doc.pages[pdf.page]);
      }
      if (_closed || bloc.isClosed || bloc.state.pageName != state.pageName) {
        return false;
      }
      _target = target;
      _activeId = pdf.id;
      _marks = _annotations
          .marks((_pending[pdf.id] ?? pdf).annotationChanges)
          .toList();
      _selected = _marks.firstWhereOrNull((m) => m.key == key);
      return true;
    } catch (e, trace) {
      talker.error('Could not read PDF annotations', e, trace);
      return false;
    }
  }

  void _refresh() {
    bloc.editorController.toolCubit.refreshToolbar(bloc);
    bloc.refreshForegrounds();
  }

  void _update(String key, Map<String, dynamic> patch) {
    final state = bloc.state;
    final pdf = _target?.element;
    if (_closed ||
        state is! DocumentLoadSuccess ||
        pdf == null ||
        !state.page.content.contains(pdf)) {
      return;
    }
    final edits = {...(_pending[pdf.id] ?? pdf).annotationChanges};
    if (patch['deleted'] == true) {
      edits.remove(key);
      if (!key.startsWith('new:')) edits[key] = patch;
    } else {
      edits[key] = {...?edits[key] as Map?, ...patch};
    }
    _selected = null;
    _lastTap = null;
    _range = null;
    final edited = _pending[pdf.id!] = pdf.withAnnotations(edits);
    bloc.add(
      ElementsChanged({
        pdf.id!: [edited],
      }, pageName: state.pageName),
    );
    _refresh();
  }

  Future<void> _comment(
    BuildContext context,
    Offset at, [
    PdfMark? mark,
  ]) async {
    final l = AppLocalizations.of(context);
    var text = mark?.spec.content ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.pdfComment),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          minLines: 2,
          maxLines: 6,
          onChanged: (value) => text = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, text.trim()),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (_closed ||
        result == null ||
        result.isEmpty ||
        mark?.spec.content == result) {
      return;
    }
    _update(
      mark?.key ?? 'new:${createUniqueId()}',
      mark == null ? _annotations.comment(at, result) : {'text': result},
    );
  }

  @override
  bool canChange(PointerDownEvent event, EventContext context) =>
      event.buttons != kPrimaryButton;

  @override
  Future<void> onPointerDown(
    PointerDownEvent event,
    EventContext context,
  ) async {
    final state = context.getState();
    if (state == null || event.buttons != kPrimaryButton) return;
    if (_pickingColor || (_tool == _PdfTool.pen && _selected != null)) return;
    if (_pointer != null) {
      resetInput(bloc);
      return;
    }
    final at = context.getCameraTransform().localToGlobal(event.localPosition);
    final pages = bloc.editorController.rendererCubit.renderers.reversed
        .whereType<PdfRenderer>()
        .where(
          (r) => state.isLayerVisible(r.layer) && r.containsCanvasPoint(at),
        )
        .toList();
    if (pages.isEmpty) {
      final controller = bloc.editorController;
      controller.toolCubit.resetTemporaryHandler(
        bloc,
        true,
        controller.rendererCubit,
      );
      return;
    }
    var index = pages.indexWhere((r) => r.element.id == _activeId);
    final selecting = _tool == _PdfTool.select;
    final repeat =
        selecting &&
        index >= 0 &&
        _lastTap != null &&
        (pages[index].pagePoint(at, _annotations.geometry) - _lastTap!)
                .distance <=
            5;
    final previous = repeat ? _selected?.key : null;
    if (index < 0 || (selecting && !repeat)) index = 0;
    if (repeat && previous == null) index = (index + 1) % pages.length;
    final hit = pages[index];
    _pointer = event.pointer;
    if (!await _activate(hit)) {
      _pointer = null;
      final host = context.buildContext;
      if (host.mounted) {
        ScaffoldMessenger.maybeOf(host)?.showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(host).pdfEditFailed)),
        );
      }
      return;
    }
    if (_closed || (_pointer != null && _pointer != event.pointer)) return;
    var p = hit.pagePoint(at, _annotations.geometry);
    if (_pointer == null) {
      if (selecting) await _select(p, after: previous);
      _refresh();
      return;
    }
    _stroke
      ..clear()
      ..add(p);
    if (selecting) {
      await _select(p, after: previous);
      if (_closed) return;
      if (_pointer != event.pointer) {
        _refresh();
        return;
      }
      // After the last annotation and the underlying text, try the next PDF.
      if (previous != null && _selected == null && _range == null) {
        final next = pages[(index + 1) % pages.length];
        if (next == hit || await _activate(next)) {
          p = next.pagePoint(at, _annotations.geometry);
          _stroke
            ..clear()
            ..add(p);
          await _select(p);
        }
      }
    }
    _refresh();
  }

  @override
  bool onScaleStart(ScaleStartDetails details, EventContext context) {
    if (details.pointerCount == 1 &&
        _pointer != null &&
        (_drawing || _range != null || _selected?.editable == true)) {
      return true;
    }
    resetInput(bloc);
    return false;
  }

  @override
  void onScaleStartAbort(ScaleStartDetails details, EventContext context) =>
      resetInput(bloc);

  @override
  void onPointerMove(PointerMoveEvent event, EventContext context) {
    if (_pointer != event.pointer || _stroke.isEmpty) return;
    final p = _target!.pagePoint(
      context.getCameraTransform().localToGlobal(event.localPosition),
      _annotations.geometry,
    );
    if (!_page.contains(p)) return;
    final range = _range;
    if (_drawing) {
      _stroke.add(p);
    } else if (range != null && _anchor != null) {
      final index = _annotations.characterAt(range.pageText, p, nearest: true);
      if (index != null) {
        _range = range.pageText.getRangeFromAB(_anchor!, index);
      }
    } else if (_selected?.editable == true &&
        _selected?.spec.type != PdfAnnotationType.highlight) {
      final delta = p - _stroke.first;
      final bounds = _annotations.bounds(_selected!).shift(delta);
      if (_page.contains(bounds.topLeft) &&
          _page.contains(bounds.bottomRight)) {
        _drag = delta;
      }
    }
    context.refreshForegrounds();
  }

  @override
  void onPointerUp(PointerUpEvent event, EventContext context) {
    if (event.pointer != _pointer) return;
    if (_stroke.isEmpty) return resetInput(bloc);
    final mark = _selected;
    if (_drawing) {
      final last = _target!.pagePoint(
        context.getCameraTransform().localToGlobal(event.localPosition),
        _annotations.geometry,
      );
      if (_page.contains(last) && last != _stroke.last) _stroke.add(last);
      _update(
        'new:${createUniqueId()}',
        _annotations.ink(_stroke, color: _penColor, width: _penWidth),
      );
    } else if (_tool == _PdfTool.comment) {
      _comment(context.buildContext, _stroke.first);
    } else if (mark != null && _drag != Offset.zero) {
      final delta =
          _annotations.toPage(_drag) - _annotations.toPage(Offset.zero);
      final prior = _target!.element.annotationChanges[mark.key] as Map?;
      _update(mark.key, {
        'x': (prior?['x'] ?? 0) + delta.dx,
        'y': (prior?['y'] ?? 0) + delta.dy,
      });
    }
    resetInput(bloc);
  }

  @override
  void resetInput(DocumentBloc bloc) {
    _pointer = null;
    _drag = Offset.zero;
    _stroke.clear();
    bloc.refreshForegrounds();
  }

  @override
  void onPointerCancel(PointerCancelEvent event, EventContext context) =>
      resetInput(bloc);

  @override
  void dispose(DocumentBloc bloc) => _closed = true;

  @override
  void onDocumentRestored(DocumentBloc bloc) {
    _target = null;
    _range = null;
    _selected = null;
    _pickingColor = false;
    _lastTap = null;
    _pending.clear();
    resetInput(bloc);
    bloc.editorController.toolCubit.refreshToolbar(bloc);
  }

  @override
  bool onRendererUpdated(
    DocumentPage page,
    Renderer old,
    List<Renderer> updated,
  ) {
    for (final renderer in updated.whereType<PdfRenderer>()) {
      if (_pending[renderer.element.id] == renderer.element) {
        _pending.remove(renderer.element.id);
      }
    }
    if (old.element != _target?.element) return false;
    _target = updated.whereType<PdfRenderer>().firstOrNull;
    final pdf = _target?.element;
    _marks = pdf == null
        ? []
        : _annotations.marks(pdf.annotationChanges).toList();
    _selected = null;
    return true;
  }

  @override
  List<Renderer> createForegrounds(
    EditorController editorController,
    NoteData document,
    DocumentPage page,
    DocumentInfo info, [
    Area? currentArea,
  ]) => [if (_target != null) _PdfOverlay(this)];

  @override
  PreferredSizeWidget getToolbar(DocumentBloc bloc) => PreferredSize(
    preferredSize: const Size.fromHeight(48),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final l = AppLocalizations.of(context);
        final mark = _selected;
        final controller = bloc.editorController;
        final pdf =
            _target?.element ??
            bloc.state.page?.content.whereType<PdfElement>().firstWhereOrNull(
              (p) => p.id == _activeId,
            );
        final compact = constraints.maxWidth < 640;
        void select(_PdfTool mode) {
          _tool = mode;
          _lastTap = null;
          _range = null;
          _selected = null;
          _refresh();
        }

        final color = mark?.color ?? _highlightColor;
        Widget colorButton() => IconButton(
          tooltip: LeapLocalizations.of(context).color,
          icon: DecoratedBox(
            decoration: BoxDecoration(
              color: color.toColor(),
              border: Border.all(color: ColorScheme.of(context).outline),
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: 24),
          ),
          onPressed: () {
            _pickingColor = true;
            _refresh();
          },
        );
        if (_pickingColor) {
          return ColorToolbarView(
            actions: [
              BackButton(
                onPressed: () {
                  _pickingColor = false;
                  _refresh();
                },
              ),
            ],
            color: color,
            onChanged: (value) {
              _pickingColor = false;
              final opaque = value.withValues(a: 255);
              if (mark == null ||
                  mark.spec.type == PdfAnnotationType.highlight) {
                _highlightColor = opaque;
              }
              if (mark == null) {
                _refresh();
              } else {
                _update(mark.key, {'color': opaque.value});
              }
            },
          );
        }
        if (_tool == _PdfTool.pen) {
          return ColorToolbarView(
            actions: [
              BackButton(onPressed: () => select(.select)),
              if (mark != null)
                IconButton(
                  tooltip: l.save,
                  icon: const PhosphorIcon(PhosphorIconsLight.check),
                  onPressed: () {
                    _tool = .select;
                    _update(mark.key, {
                      'color': _penColor.value,
                      'width': _penWidth,
                    });
                  },
                ),
            ],
            color: _penColor,
            strokeWidth: _penWidth,
            onChanged: (color) {
              _penColor = color.withValues(a: 255);
              _refresh();
            },
            onStrokeWidthChanged: (width) {
              if (!width.isFinite || width <= 0) return;
              _penWidth = width;
              _refresh();
            },
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_range != null) ...[
                BackButton(onPressed: () => select(.select)),
                if (_canCopy)
                  IconButton(
                    tooltip: l.copy,
                    icon: const PhosphorIcon(PhosphorIconsLight.copy),
                    onPressed: _copy,
                  ),
                IconButton(
                  tooltip: l.highlighter,
                  icon: const PhosphorIcon(
                    PhosphorIconsLight.highlighterCircle,
                  ),
                  onPressed: () => _update(
                    'new:${createUniqueId()}',
                    _annotations.highlight(_range!, color: _highlightColor),
                  ),
                ),
                colorButton(),
                IconButton(
                  tooltip: l.pdfComment,
                  icon: const PhosphorIcon(PhosphorIconsLight.chatText),
                  onPressed: () => _comment(
                    context,
                    _annotations
                        .canvasRect(_annotations.textBoxes(_range!).last)
                        .centerRight,
                  ),
                ),
              ] else if (mark == null) ...[
                for (final (mode, icon, label, hint) in [
                  (
                    _PdfTool.select,
                    PhosphorIconsLight.cursor,
                    l.select,
                    l.pdfSelectHint,
                  ),
                  (_PdfTool.pen, PhosphorIconsLight.pen, l.pen, l.pen),
                  (
                    _PdfTool.comment,
                    PhosphorIconsLight.chatText,
                    l.pdfComment,
                    l.pdfCommentHint,
                  ),
                ])
                  if (compact)
                    IconButton.filledTonal(
                      tooltip: label,
                      icon: PhosphorIcon(icon),
                      isSelected: _tool == mode,
                      style: IconButton.styleFrom(
                        backgroundColor: _tool == mode
                            ? ColorScheme.of(context).secondaryContainer
                            : Colors.transparent,
                        foregroundColor: ColorScheme.of(context).onSurface,
                      ),
                      onPressed: () => select(mode),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ChoiceChip(
                        tooltip: hint,
                        showCheckmark: false,
                        avatar: PhosphorIcon(icon, size: 18),
                        label: Text(label),
                        selected: _tool == mode,
                        onSelected: (_) => select(mode),
                      ),
                    ),
              ] else ...[
                BackButton(onPressed: () => select(_PdfTool.select)),
                if (mark.spec.content.isNotEmpty)
                  Tooltip(
                    message: mark.spec.content,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: compact ? 112 : 240,
                      ),
                      child: Text(
                        mark.spec.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                if (mark.editable &&
                    mark.spec.type == PdfAnnotationType.ink &&
                    mark.key.startsWith('new:'))
                  IconButton(
                    tooltip: l.edit,
                    icon: const PhosphorIcon(PhosphorIconsLight.pen),
                    onPressed: () {
                      _penColor = mark.color;
                      _penWidth = mark.spec.inkWidth ?? 2;
                      _tool = .pen;
                      _refresh();
                    },
                  ),
                if (mark.canEditText) ...[
                  colorButton(),
                  IconButton(
                    tooltip: mark.spec.content.isEmpty ? l.pdfComment : l.edit,
                    icon: PhosphorIcon(
                      mark.spec.content.isEmpty
                          ? PhosphorIconsLight.chatText
                          : PhosphorIconsLight.pencilSimple,
                    ),
                    onPressed: () => _comment(context, Offset.zero, mark),
                  ),
                ],
                if (mark.editable)
                  IconButton(
                    tooltip: l.delete,
                    icon: const PhosphorIcon(PhosphorIconsLight.trash),
                    onPressed: () => _update(mark.key, {'deleted': true}),
                  ),
              ],
              if (pdf != null)
                MenuAnchor(
                  menuChildren: [
                    for (final all in [false, true])
                      MenuItemButton(
                        leadingIcon: PhosphorIcon(
                          all
                              ? PhosphorIconsLight.files
                              : PhosphorIconsLight.filePdf,
                        ),
                        onPressed: () => showExportDialog(
                          context,
                          bloc: bloc,
                          format: .pdf,
                          pdf: pdf,
                          allPdfPages: all,
                        ),
                        child: Text(all ? l.allPdfPages : l.currentPdfPage),
                      ),
                  ],
                  builder: (context, menu, _) => IconButton(
                    tooltip: l.exportPdf,
                    icon: const PhosphorIcon(PhosphorIconsLight.export),
                    onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                  ),
                ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                icon: const PhosphorIcon(PhosphorIconsLight.check),
                onPressed: () => controller.toolCubit.resetTemporaryHandler(
                  bloc,
                  true,
                  controller.rendererCubit,
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _PdfOverlay extends Renderer<PdfPageHandler> {
  _PdfOverlay(super.element);

  @override
  void transformCanvas(Canvas canvas, CameraTransform transform) =>
      element._target?.transformCanvas(canvas, transform);
  @override
  void build(
    Canvas canvas,
    Size size,
    NoteData document,
    DocumentPage page,
    DocumentInfo info,
    CameraTransform transform, [
    ColorScheme? colorScheme,
    bool foreground = false,
  ]) {
    final target = element._target;
    if (target == null) return;
    final notes = element._annotations;
    target.transformPageCanvas(canvas, notes.geometry);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 / transform.size
      ..color = colorScheme?.primary ?? Colors.blue;
    canvas.drawRect(element._page, outline);
    if (element._range case final range?) {
      final paint = Paint()..color = outline.color.withValues(alpha: .28);
      for (final box in notes.textBoxes(range)) {
        canvas.drawRect(notes.canvasRect(box), paint);
      }
    }
    if (element._selected case final mark?) {
      canvas.drawRect(
        notes.bounds(mark).shift(element._drag).inflate(2),
        outline,
      );
    }
    if (element._drawing && element._stroke.length > 1) {
      canvas.drawPath(
        Path()..addPolygon(element._stroke, false),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = element._penColor.toColor()
          ..strokeWidth = element._penWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}
