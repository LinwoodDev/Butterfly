import 'dart:ui';

import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/document_search.dart';
import 'package:butterfly/services/recognition/search_index.dart';
import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';

IndexedLine ink(String text, String page, [double x = 0]) => IndexedLine(
  text: text,
  page: page,
  bounds: Rect.fromLTWH(x, 0, 10, 10),
  elementIds: [],
);

void main() {
  test('ranks phrases, same-line, nearby page hits and fuzzy matches', () {
    final results = SearchResults('Hallo Welt', const SearchOptions());
    final near = ink('Hallo', 'split', 5);
    final matches = results.merge([
      ink('Hallo Welx', 'fuzzy'),
      near,
      ink('Hallo', 'split', 1000),
      ink('Welt', 'split', 15),
      ink('Welt und Hallo', 'one'),
      ink('Hallo Welt', 'phrase'),
      ink('Hallo', 'different page'),
    ]);
    expect(matches.map((m) => m.parts.first.page), [
      'phrase',
      'one',
      'split',
      'fuzzy',
    ]);
    expect(matches[2].parts.first.line, same(near));
    expect(matches[2].bounds, const Rect.fromLTWH(5, 0, 20, 10));
    expect(matches.last.errors, 1);
    expect(results.merge([near, ink('Welt', 'elsewhere')]), isEmpty);
  });

  test(
    'uses the live page and newly indexed ink without leaking old hits',
    () async {
      final data = DocumentDefaults.createDocument();
      final id = data.getPages(true).single;
      final page = DocumentPage(
        layers: [
          DocumentLayer(content: [MarkdownElement(text: 'مرحبا')]),
        ],
      );
      final results = await searchDocument(
        data,
        id,
        page,
        'مرحبا بالعالم',
        const SearchOptions(),
        [],
      );
      final other = ink('بالعالم', 'other');
      expect(results.merge([other]), isEmpty);
      final match = results.merge([other, ink('بالعالم', id)]).single;
      expect(match.parts.map((p) => p.text), ['مرحبا', 'بالعالم']);
      expect(results.merge([]), isEmpty);
    },
  );

  test('quoted phrases require consecutive text and disable fuzzy matches', () {
    final results = SearchResults('"Hallo Welt"', const SearchOptions());
    expect(
      results
          .merge([
            ink('Hallo', 'split'),
            ink('Welt', 'split'),
            ink('Hallo Welx', 'fuzzy'),
            ink('Hallo Welt!', 'exact'),
          ])
          .single
          .parts
          .single
          .page,
      'exact',
    );
  });

  test('one occurrence cannot satisfy overlapping terms', () {
    final results = SearchResults('test testing', const SearchOptions());
    final part = results
        .merge([ink('testing', 'short'), ink('testing and test', 'complete')])
        .single
        .parts
        .single;
    expect(part.page, 'complete');
    expect(part.hits.values.map((h) => h.start), unorderedEquals([0, 12]));
  });
}
