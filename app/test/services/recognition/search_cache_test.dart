import 'dart:convert';

import 'package:butterfly/services/recognition/search_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';

void main() {
  late MockKeyFileSystem files;
  late HandwritingCache cache;

  setUp(() {
    files = MockKeyFileSystem();
    cache = HandwritingCache(fileSystem: files);
  });

  test(
    'reopens line snapshots by document and model without exposing paths',
    () async {
      const doc = '../Private/Notes.bfly';
      const lines = {'a': 'Straße', 'b': ''};
      await cache.write(doc, 'German', lines);
      final reopened = HandwritingCache(fileSystem: files);
      expect(await reopened.hasDocument(doc), isTrue);
      expect(await reopened.read(doc, 'German'), lines);
      expect(await reopened.read(doc, 'English'), isNull);
      expect(await reopened.read('Other', 'German'), isNull);
      expect(
        await files.getKeys(),
        everyElement(isNot(matches('Private|German'))),
      );
      await reopened.write(doc, 'German', {'b': 'Grüße'});
      expect(await reopened.read(doc, 'German'), {'b': 'Grüße'});
    },
  );

  test('damaged snapshots behave like cache misses', () async {
    await cache.write('doc', 'model', {'a': 'line'});
    final key = (await files.getKeys()).singleWhere((k) => k.endsWith('.json'));
    for (final data in ['{', '{"a":1}']) {
      await files.updateFile(key, utf8.encode(data));
      expect(await cache.read('doc', 'model'), isNull);
    }
  });

  test(
    'encryption can purge all models of one document including pending writes',
    () async {
      await cache.write('private', 'one', {'a': 'old'});
      await cache.write('other', 'one', {'a': 'public'});
      final pending = cache.write('private', 'two', {'a': 'new'});
      await cache.removeDocument('private');
      await pending;
      expect(await cache.hasDocument('private'), isFalse);
      expect(await cache.read('private', 'one'), isNull);
      expect(await cache.read('private', 'two'), isNull);
      expect(await cache.read('other', 'one'), {'a': 'public'});
    },
  );

  test(
    'clearing excludes in-flight writes and late results from older jobs',
    () async {
      final started = cache.generation.value;
      final pending = cache.write('doc', 'model', {'a': 'pending'});
      await cache.clear();
      await pending;
      await cache.write('doc', 'model', {'a': 'late'}, generation: started);
      expect(await files.getKeys(), isEmpty);
      await cache.write('doc', 'model', {});
      expect(await cache.hasDocument('doc'), isTrue);
    },
  );
}
