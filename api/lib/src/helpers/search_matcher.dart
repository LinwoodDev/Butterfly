/// A match in the original text. Offsets can be passed directly to substring.
class const SearchHit(
  final int start,
  final int end,
  final int errors,
  final int similarity,
);

/// Literal substring search with optional spelling variants and edit tolerance.
///
/// Distances are measured in Unicode code points. A transposition of two
/// adjacent characters counts as one error. Queries longer than 128 code
/// points use literal matching to keep work bounded on large documents.
final class SearchMatcher implements Pattern {
  final bool caseSensitive;
  final bool normalize;
  final RegExp _literal;
  final List<int> _query;
  final int _limit;
  final List<int> _pairs;
  final int _minLength;
  final int _units;

  factory SearchMatcher(
    String query, {
    bool caseSensitive = false,
    bool fuzzy = false,
    int? tolerancePercent,
    bool normalize = false,
  }) {
    final runes = (caseSensitive ? query.runes : query.runes.map(_lower))
        .toList(growable: false);
    final length = runes.length;
    final limit = !fuzzy || length > 128
        ? 0
        : tolerancePercent != null
        ? length * tolerancePercent.clamp(0, 99) ~/ 100
        : switch (length) {
            <= 3 => 0,
            <= 7 => 1,
            <= 12 => 2,
            _ => length ~/ 5,
          };
    normalize = normalize && length <= 128;
    final pairs = [
      if (normalize)
        for (var i = 1; i < length; i++) _combine(runes[i - 1], runes[i]),
    ];
    // Each edit or paired spelling can shorten the text by one rune.
    final alternatives = pairs.where((pair) => pair >= 0).length;
    // Keep ordinary literal queries on the fast path even when alternative
    // spellings are enabled in the search preferences.
    if (normalize && alternatives == 0 && !query.contains(_umlautOrSharpS)) {
      normalize = false;
    }
    return SearchMatcher._(
      caseSensitive,
      normalize,
      RegExp(RegExp.escape(query), caseSensitive: caseSensitive, unicode: true),
      runes,
      limit,
      pairs,
      length - limit - alternatives,
      query.length,
    );
  }

  SearchMatcher._(
    this.caseSensitive,
    this.normalize,
    this._literal,
    this._query,
    this._limit,
    this._pairs,
    this._minLength,
    this._units,
  );

  /// Returns the best occurrence, preferring literal text over variants.
  SearchHit? best(String text) {
    if (_query.isEmpty) return null;
    final literal = _literal.firstMatch(text);
    if (literal != null) return SearchHit(literal.start, literal.end, 0, 100);
    if (_limit == 0 && !normalize) return null;
    SearchHit? result;
    for (final hit in _scan(text, 0)) {
      if (hit.errors == 0) return hit;
      if (result == null || hit.errors < result.errors) result = hit;
    }
    return result;
  }

  @override
  Iterable<Match> allMatches(String string, [int start = 0]) sync* {
    if (_query.isEmpty) return;
    if (_limit == 0 && !normalize) {
      yield* _literal.allMatches(string, start);
      return;
    }
    for (final hit in _scan(string, start)) {
      yield _SearchMatch(this, string, hit);
    }
  }

  @override
  Match? matchAsPrefix(String string, [int start = 0]) {
    if (_query.isEmpty) return null;
    final literal = _literal.matchAsPrefix(string, start);
    if (literal != null || _limit == 0 && !normalize) return literal;
    final hit = _scan(string, start, anchored: true).firstOrNull;
    return hit == null ? null : _SearchMatch(this, string, hit);
  }

  // Optimal string alignment with a free prefix. Keep only the rows needed
  // for edits and adjacent transpositions, plus the corresponding offsets.
  Iterable<SearchHit> _scan(
    String text,
    int start, {
    bool anchored = false,
  }) sync* {
    final n = _query.length;
    final it = RuneIterator.at(text, start);
    if (text.length - start < _minLength) return;
    var previous = _Row(n, start), older = _Row(n, start), row = _Row(n, start);
    var last = -1;
    SearchHit? pending;
    var nextStart = start;
    while (it.moveNext()) {
      final end = it.rawIndex + it.currentSize;
      final c = caseSensitive ? it.current : _lower(it.current);
      final pair = normalize ? _combine(last, c) : -1;
      row.cost[0] = anchored ? previous.cost[0] + 1 : 0;
      row.offset[0] = anchored ? start : end;
      for (var j = 1; j <= n; j++) {
        final q = _query[j - 1];
        var cost = previous.cost[j - 1] + (q == c ? 0 : 1);
        var offset = previous.offset[j - 1];
        if (previous.cost[j] + 1 < cost) {
          cost = previous.cost[j] + 1;
          offset = previous.offset[j];
        }
        if (row.cost[j - 1] + 1 < cost) {
          cost = row.cost[j - 1] + 1;
          offset = row.offset[j - 1];
        }
        if (j > 1 &&
            last == q &&
            c == _query[j - 2] &&
            older.cost[j - 2] + 1 < cost) {
          cost = older.cost[j - 2] + 1;
          offset = older.offset[j - 2];
        }
        // Keep the original rune count for scoring. For example, ß -> .
        // costs one error even when ß and ss are considered equivalent.
        if (pair == q && older.cost[j - 1] < cost) {
          cost = older.cost[j - 1];
          offset = older.offset[j - 1];
        }
        if (normalize && j > 1) {
          final queryPair = _pairs[j - 2];
          if (queryPair == c && previous.cost[j - 2] < cost) {
            cost = previous.cost[j - 2];
            offset = previous.offset[j - 2];
          }
          // Both forms can span two runes, e.g. ue and u + diaeresis.
          if (pair >= 0 && queryPair == pair && older.cost[j - 2] < cost) {
            cost = older.cost[j - 2];
            offset = older.offset[j - 2];
          }
        }
        row.cost[j] = cost;
        row.offset[j] = offset;
      }

      final errors = row.cost[n];
      final from = row.offset[n];
      if (pending != null &&
          (pending.errors == 0 ||
              it.rawIndex - pending.end > 4 * n ||
              (errors <= _limit && from >= pending.end))) {
        yield pending;
        nextStart = pending.end;
        if (anchored) return;
        pending = null;
      }
      if (errors <= _limit &&
          from >= nextStart &&
          (pending == null ||
              errors < pending.errors ||
              (errors == pending.errors &&
                  from == pending.start &&
                  end - from <= _units &&
                  c > 32))) {
        pending = SearchHit(
          from,
          end,
          errors,
          (100 * (n - errors) / n).round(),
        );
      }
      if (anchored && row.cost[0] > n * 2 + _limit) break;
      last = c;
      final next = older;
      older = previous;
      previous = row;
      row = next;
    }
    if (pending != null) yield pending;
  }
}

class _Row {
  final List<int> cost, offset;

  _Row(int n, int start)
    : cost = List.generate(n + 1, (i) => i, growable: false),
      offset = List.filled(n + 1, start);
}

int _lower(int rune) => rune < 128
    ? (rune >= 65 && rune <= 90 ? rune + 32 : rune)
    : String.fromCharCode(rune).toLowerCase().runes.first;

// German alternative spellings and decomposed diaereses.
final _umlautOrSharpS = RegExp('[ÄÖÜäöüßẞ]');

int _combine(int a, int b) => switch ((a, b)) {
  (115, 115) => 0xdf, // ss
  (83, 83) => 0x1e9e, // SS
  (97, 101 || 0x308) => 0xe4, // ä
  (111, 101 || 0x308) => 0xf6, // ö
  (117, 101 || 0x308) => 0xfc, // ü
  (65, 69 || 101 || 0x308) => 0xc4, // Ä
  (79, 69 || 101 || 0x308) => 0xd6, // Ö
  (85, 69 || 101 || 0x308) => 0xdc, // Ü
  _ => -1,
};

final class _SearchMatch(this.pattern, this.input, this.hit) implements Match {
  @override
  final SearchMatcher pattern;
  @override
  final String input;
  final SearchHit hit;
  @override
  int get start => hit.start;
  @override
  int get end => hit.end;
  @override
  int get groupCount => 0;
  @override
  String group(int group) {
    if (group != 0) throw RangeError.index(group, this, 'group', null, 1);
    return input.substring(start, end);
  }

  @override
  String operator [](int group) => this.group(group);
  @override
  List<String> groups(List<int> groupIndices) =>
      groupIndices.map(group).toList();
}
