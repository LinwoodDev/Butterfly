import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/cursor.dart';
import '../renderer.dart';

class EraserInfo {
  final double strokeWidth;

  EraserInfo(this.strokeWidth);
}

class EraserCursor extends Renderer<ToolCursorData<EraserInfo>> {
  EraserCursor(super.element);

  @override
  Offset paintOrigin(CameraTransform transform) =>
      transform.localToGlobal(element.position);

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
    final radius = element.tool.strokeWidth;
    // Keep both edges visible over light, dark, and transparent backgrounds,
    // even when the document is zoomed out.
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 4 / transform.size;
    canvas.drawCircle(Offset.zero, radius, paint);
    canvas.drawCircle(
      Offset.zero,
      radius,
      paint
        ..color = Colors.black
        ..strokeWidth = 1 / transform.size,
    );
  }
}
