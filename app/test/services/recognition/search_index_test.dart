import 'dart:async';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/search_cache.dart';
import 'package:butterfly/services/recognition/search_index.dart';
import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';

class _Store extends Fake implements RecognitionModelStore {
  @override
  Future<List<InstalledModel>> list() async => const [
    InstalledModel(
      id: 'model',
      profile: 'ctc-strokes-v1',
      name: 'Model',
      languages: [],
      size: 1,
    ),
  ];
}

class _Recognizer extends Fake implements BackgroundRecognition {
  final calls = <String>[];
  int prepared = 0;
  Completer<String>? pending;

  @override
  Future<HandwritingModel> prepare(String modelId) async {
    prepared++;
    return const HandwritingModel(
      profile: 'ctc-strokes-v1',
      vocabulary: ['', 'a'],
      height: 1,
      maxWidth: 1024,
    );
  }

  @override
  Future<String> recognize(InkLine line) async {
    final stroke = line.strokes.single.element;
    calls.add(stroke.id!);
    final wait = pending;
    pending = null;
    if (wait != null) return wait.future;
    return 'width ${stroke.points.last.x.round()}';
  }

  @override
  void close() {}
}

DocumentPage _page(double width, {bool second = true, String id = 'a'}) =>
    DocumentPage(
      layers: [
        DocumentLayer(
          id: 'layer',
          content: [
            PenElement(id: id, points: [PathPoint(0, 0), PathPoint(width, 20)]),
            if (second)
              PenElement(
                id: 'b',
                points: const [PathPoint(0, 80), PathPoint(30, 100)],
              ),
          ],
        ),
      ],
    );

void main() {
  const document = 'note.bfly';
  late MockKeyFileSystem files;
  late _Recognizer recognizer;
  late NoteData data;
  late String pageId;
  late HandwritingIndex index;
  late SearchPreferences preferences;

  HandwritingIndex open() => HandwritingIndex(
    store: _Store(),
    cache: HandwritingCache(fileSystem: files),
    preferences: preferences,
    recognition: recognizer,
    viewport: () => const Rect.fromLTRB(0, 75, 100, 105),
  );

  void update(DocumentPage page) =>
      index.update(data, page, pageId, documentId: document);

  setUp(() {
    files = MockKeyFileSystem();
    preferences = SearchPreferences();
    recognizer = _Recognizer();
    (data, pageId) = NoteData(Archive()).setPage(_page(10), 'Page');
    index = open();
  });

  tearDown(() => index.dispose());

  testWidgets(
    'automatic indexing pauses while hidden and stops when disabled',
    (tester) async {
      preferences.value = const SearchOptions(mode: IndexMode.automatic);
      index.setPaused(true);
      update(_page(10));
      await tester.pump(const Duration(seconds: 4));
      expect(recognizer.calls, isEmpty);
      index.setPaused(false);
      await tester.pump(const Duration(seconds: 1));
      expect(index.lines, hasLength(2));

      update(_page(15));
      preferences.value = const SearchOptions(mode: IndexMode.disabled);
      index.request();
      await tester.pump(const Duration(seconds: 4));
      expect(index.lines, isEmpty);
      expect(recognizer.calls, hasLength(2));
    },
  );

  testWidgets(
    'indexes visible ink before the rest of the page and nearby pages',
    (tester) async {
      data = NoteData(Archive())
          .setPage(_page(50, second: false, id: 'far'), 'Far')
          .$1;
      data = data.setPage(_page(40, second: false, id: 'near'), 'Near').$1;
      (data, pageId) = data.setPage(_page(10), 'Current');
      update(_page(10));
      index.request();
      await tester.pump(const Duration(seconds: 1));
      expect(recognizer.calls, ['b', 'a', 'near', 'far']);
      expect(index.lines.last.page, data.resolvePageId('Far'));
    },
  );

  testWidgets(
    'on-demand search resumes on reopen and only recognizes changed ink',
    (tester) async {
      update(_page(10));
      await tester.pump(const Duration(seconds: 4));
      expect(recognizer.calls, isEmpty);
      index.request();
      await tester.pump(const Duration(seconds: 1));
      expect(
        index.lines.map((l) => l.text),
        unorderedEquals(['width 10', 'width 30']),
      );

      index.dispose();
      index = open();
      recognizer.calls.clear();
      recognizer.prepared = 0;
      update(_page(10));
      await tester.pump(const Duration(seconds: 4));
      expect(
        index.lines.map((l) => l.elementIds.single),
        unorderedEquals(['a', 'b']),
      );
      expect(recognizer.calls, isEmpty);
      expect(recognizer.prepared, 0);

      update(_page(15));
      await tester.pump(const Duration(seconds: 2));
      update(_page(20));
      await tester.pump(const Duration(seconds: 2));
      expect(recognizer.calls, isEmpty);
      await tester.pump(const Duration(seconds: 2));
      expect(recognizer.calls, ['a']);
      expect(
        index.lines.map((l) => l.text),
        unorderedEquals(['width 20', 'width 30']),
      );

      update(_page(20, second: false));
      await tester.pump(const Duration(seconds: 4));
      expect(index.lines.single.elementIds, ['a']);
      expect(recognizer.calls, ['a']);
    },
  );

  testWidgets('a superseded recognition cannot publish a stale result', (
    tester,
  ) async {
    final pending = Completer<String>();
    recognizer.pending = pending;
    update(_page(10, second: false));
    index.request();
    await tester.pump(const Duration(seconds: 1));
    expect(recognizer.calls, ['a']);
    update(_page(20, second: false));
    pending.complete('stale');
    await tester.pump();
    expect(index.lines, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    expect(index.lines.single.text, 'width 20');
    final saved = await HandwritingCache(fileSystem: files)
        .read(document, 'model');
    expect(saved!.values, ['width 20']);
  });

  testWidgets(
    'encrypting a note purges the index and keeps further results in memory',
    (tester) async {
      update(_page(10));
      index.request();
      await tester.pump(const Duration(seconds: 1));
      // The OS can evict the activation marker independently of a transcript.
      final keys = await files.getKeys();
      await files.deleteFile(
        keys.singleWhere((key) => key.endsWith('.active')),
      );
      expect(await files.getKeys(), hasLength(1));

      data = data.changePassword('secret');
      update(_page(20));
      await tester.pump(const Duration(seconds: 4));
      expect(index.lines.map((l) => l.text), contains('width 20'));
      expect(await files.getKeys(), isEmpty);
    },
  );
}
