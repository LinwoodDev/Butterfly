import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:test/test.dart';

Future<NoteData> _loadV7(String kind) async {
  final bytes = await File('test/assets/${kind}_v7.bfly').readAsBytes();
  return NoteData.fromData(NoteData.fromData(bytes).exportAsBytes());
}

void main() {
  test(
    'unversioned v7 template keeps its directory and nested document',
    () async {
      final template = await _loadV7('template');
      expect(template.type, NoteFileType.template);
      expect(template.getMetadata()!.directory, 'Archive');
      final doc = template.createDocument();
      expect(
        (doc.getFirstPage()!.content.first as TextElement).area.paragraph.text,
        'Version 7',
      );
      expect(doc.getInfo()!.tools.first.name, 'Labels');
    },
  );

  test('unversioned v7 pack retains its embedded style', () async {
    final pack = await _loadV7('pack');
    expect(pack.type, NoteFileType.pack);
    expect(pack.getStyle('Material'), isNotNull);
  });

  for (var version = 7; version <= 13; version++) {
    // Cover JSON to encrypted ZIP, a bundled legacy pack and a current ZIP.
    final encrypt = const {7, 11, 13}.contains(version);
    for (final password in [null, if (encrypt) 'fixture-password']) {
      final mode = password == null ? 'plain' : 'encrypted';
      test('v$version opens, edits and reopens ($mode)', () async {
        var bytes = await File('test/assets/document_v$version.bfly')
            .readAsBytes();
        if (password != null) {
          if (version == 7) {
            // The original v7 writer omitted the version. Also cover explicit v7.
            final json = jsonDecode(utf8.decode(bytes)) as Map;
            bytes = utf8.encode(jsonEncode({...json, 'fileVersion': 7}));
          } else {
            bytes = ZipEncoder(password: password)
                .encodeBytes(ZipDecoder().decodeBytes(bytes));
          }
        }
        final opened = NoteData.fromData(
          bytes,
          password: version == 7 ? null : password,
        );
        final pageName = opened.getPages().single;
        final page = opened.getPage(pageName)!;
        final layer = page.layers.single;
        final info = opened.getInfo()!;
        final edited = page.copyWith(
          layers: [
            layer.copyWith(
              content: [
                ...layer.content,
                PadElement.markdown(text: 'Edited'),
              ],
            ),
          ],
        );
        var saved = opened.setPage(edited, pageName).$1.setInfo(info);
        if (version == 7 && password != null) {
          saved = saved.changePassword(password);
        }
        final exported = saved.exportAsBytes();
        expect(NoteFile(exported).isEncrypted(), password != null);
        final reopened = NoteData.fromData(exported, password: password);
        expect(reopened.getMetadata()!.fileVersion, kFileVersion);
        expect(reopened.getPages(), [pageName]);
        final content = reopened.getPage(pageName)!.content;
        expect(content, hasLength(version == 7 ? 3 : 4));
        expect(
          (content.first as TextElement).area.paragraph.text,
          version == 11 ? 'Butterfly 2.3.4' : 'Version $version',
        );
        if (version >= 8) {
          expect((content[1] as MarkdownElement).text, '**Markdown**');
        }
        final stroke = content.whereType<PenElement>().single;
        expect(stroke.points.map((point) => (point.x, point.y)), [
          (1, 2),
          (3, 4),
        ]);
        expect((content.last as MarkdownElement).text, 'Edited');
        final restored = reopened.getInfo()!;
        expect(restored.tools, [isA<LabelTool>(), isA<PenTool>()]);
        if (version == 11) {
          expect(
            (restored.tools.first as LabelTool).styleSheet!.name,
            'Material',
          );
          expect((content.first as TextElement).styleSheet!.name, 'Material');
          expect((content[1] as MarkdownElement).styleSheet!.name, 'Material');
          expect(stroke.property.paint.previewColor.value, 0);
          expect(stroke.property.fillPaint.previewColor.value, 0xff000000);
        } else {
          expect(restored.tools.first.name, 'Labels');
        }
        expect(restored.exportPresets.single.name, 'Print');
      });
    }
  }
}
