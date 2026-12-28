import 'dart:io';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:test/test.dart';

void main() {
  group('Document migration', () {
    for (final version in [kFileVersion - 1, kFileVersion]) {
      test('opening a version $version note preserves its last edit date', () {
        final updatedAt = DateTime.utc(2020, 7, 12);
        final data = NoteData(Archive()).setMetadata(
          FileMetadata(
            type: NoteFileType.document,
            fileVersion: version,
            updatedAt: updatedAt,
          ),
        );
        final opened = NoteData.fromData(data.exportAsBytes()).getMetadata()!;
        expect(opened.fileVersion, kFileVersion);
        expect(opened.updatedAt?.toUtc(), updatedAt);
      });
    }

    test(
      'v1 notes retain stroke pressure, shape style and tool order',
      () async {
        final bytes = await File('test/assets/document_v1.bfly').readAsBytes();
        final data = NoteData.fromData(bytes);
        expect(data.getPages().length, 1);

        final page = data.getPage();
        expect(page, isNotNull);
        expect(page!.content.length, 2);
        final stroke = page.content[0] as PenElement;
        expect(stroke.points.first, const PathPoint(683, 193, 0));
        expect(stroke.points.last, const PathPoint(1131, 322, 0.5));
        expect(stroke.property.strokeWidth, 5);
        final shape = page.content[1] as ShapeElement;
        expect(shape.property.strokeWidth, 5);
        expect(shape.property.shape, isA<RectangleShape>());

        final info = data.getInfo();
        expect(info, isNotNull);
        expect(info!.tools.length, 10);
        expect(info.tools[0], isA<SelectTool>());
        expect(info.tools[1], isA<PenTool>());
        expect(info.tools[2], isA<EraserTool>());
        expect((info.tools[2] as EraserTool).mode, EraserMode.path);
        expect(info.tools[3], isA<UndoTool>());
        expect(info.tools[4], isA<RedoTool>());
        expect(info.tools[5], isA<AreaTool>());
        expect(info.tools[6], isA<CollectionTool>());
        expect(info.tools[7], isA<ShapeTool>());
        expect(info.tools[8], isA<StampTool>());
        expect(info.tools[9], isA<LaserTool>());
      },
    );
  });
}
