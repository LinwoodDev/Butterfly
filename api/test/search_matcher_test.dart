import 'package:butterfly_api/butterfly_api.dart';
import 'package:test/test.dart';

void main() {
  test('scores edits on the matching part of the original line', () {
    final matcher = SearchMatcher('Straße', fuzzy: true, normalize: true);
    for (final word in ['Stra.e', 'Strae', 'Starße', 'Straxße', 'Stra8e']) {
      final text = '📍 Meine $word liegt hier';
      final hit = matcher.best(text)!;
      expect(text.substring(hit.start, hit.end), word);
      expect(hit.errors, 1);
      expect(hit.similarity, 83);
    }
    expect(matcher.best('Str..e'), isNull);
    expect(matcher.best('Stra.e Straße')!.start, 7);
  });

  test('normalizes spelling without losing offsets or case preferences', () {
    final matcher = SearchMatcher('Grüße', normalize: true);
    for (final word in ['GRUESSE', 'Grüße', 'Gru\u0308ße', 'Grüsse']) {
      final hit = matcher.best('🌍 $word!')!;
      expect(hit.errors, 0);
      expect((hit.start, hit.end), (3, 3 + word.length));
    }
    final ascii = SearchMatcher('Gruesse', normalize: true);
    expect(ascii.best('Grüße')!.errors, 0);
    expect(ascii.best('Gru\u0308ße')!.errors, 0);
    expect(SearchMatcher('Grüße').best('Gruesse'), isNull);
    expect(
      SearchMatcher(
        'Grüße',
        normalize: true,
        caseSensitive: true,
      ).best('gruesse'),
      isNull,
    );
  });

  test(
    'automatic tolerance counts code points, manual tolerance rounds down',
    () {
      expect(SearchMatcher('a🦋b', fuzzy: true).best('a.b'), isNull);
      expect(SearchMatcher('a🦋bc', fuzzy: true).best('a.bc')!.similarity, 75);
      expect(
        SearchMatcher('abcdefgh', fuzzy: true).best('ab..efgh')!.errors,
        2,
      );
      expect(
        SearchMatcher(
          'Straße',
          fuzzy: true,
          tolerancePercent: 16,
        ).best('Stra.e'),
        isNull,
      );
      expect(
        SearchMatcher(
          'Straße',
          fuzzy: true,
          tolerancePercent: 17,
        ).best('Stra.e')!.errors,
        1,
      );
    },
  );

  test(
    'supports document substring matching and non-overlapping highlights',
    () {
      final matcher = SearchMatcher('test', fuzzy: true);
      const text = '✨ Testtest tes. text';
      expect(text.contains(matcher), isTrue);
      expect(matcher.allMatches(text).map((m) => m[0]), [
        'Test',
        'test',
        'tes.',
        'text',
      ]);
      expect(matcher.matchAsPrefix('xxte.t'), isNull);
      expect(matcher.matchAsPrefix('xxte.t', 2)![0], 'te.t');
      expect(SearchMatcher('a.b').best('a+b'), isNull);
      expect(SearchMatcher('', fuzzy: true).best(text), isNull);
    },
  );
}
