part of 'handler.dart';

class GeneralHandHandler<T> extends Handler<T> {
  bool _moved = false;

  GeneralHandHandler(super.data);

  @override
  void onScaleEnd(ScaleEndDetails details, EventContext context) {
    _moved = false;
    context.updateCursor(cursor);
  }

  @override
  bool onScaleStart(ScaleStartDetails details, EventContext context) {
    _moved = true;
    context.updateCursor(cursor);
    return false;
  }

  @override
  MouseCursor get cursor =>
      _moved ? SystemMouseCursors.grabbing : SystemMouseCursors.grab;
}

class FallbackHandler<T extends Tool> extends GeneralHandHandler<T> {
  FallbackHandler(super.data);
}

class HandHandler extends GeneralHandHandler<HandTool> {
  HandHandler([HandTool? tool]) : super(tool ?? HandTool());

  @override
  Future<void> onTapUp(TapUpDetails details, EventContext context) async {
    // Temporary hand mappings (e.g. holding Space) only pan the canvas.
    if (context.getToolState().handler != this) return;
    final bloc = context.getDocumentBloc();
    final position = context.getCameraTransform().localToGlobal(
      details.localPosition,
    );
    final host = context.buildContext;
    final hit = (await bloc.rayCast(position, 0)).lastOrNull;
    if (hit is PdfRenderer &&
        host.mounted &&
        bloc.editorController.toolCubit.getHandler() == this) {
      await editPdfPage(host, bloc, hit.element, at: position);
    }
  }
}
