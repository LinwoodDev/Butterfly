import 'dart:ui';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/foundation.dart';

import 'recognition/search_index.dart';
import 'recognition/search_preferences.dart';

const _limit = 20;
const _phrase = -1;
typedef _Hits = Map<int, SearchHit>;

String _text(SearchResult result) => switch (result) {
  ElementResult e => e.text,
  PageResult e => NoteData.getPageNameFromRealName(e.name),
  AreaResult e => e.area.name,
  WaypointResult e => e.waypoint.name ?? '',
  ToolResult e => e.name,
};

/// Offsets belong to this fragment's original text, even after normalization.
class SearchFragment {
  final SearchResult? result;
  final IndexedLine? line;
  final _Hits hits;

  SearchFragment(this.hits, {this.line, this.result});

  String get text => line?.text ?? _text(result!);
  String? get page => line?.page ?? result?.getPage();

  Rect? get bounds {
    if (line != null) return line!.bounds;
    final p = result?.getPosition();
    return p == null ? null : Rect.fromLTWH(p.x, p.y, 0, 0);
  }
}

class DocumentMatch {
  final List<SearchFragment> parts;
  final int _length;

  DocumentMatch._(this.parts, this._length);

  late final errors = parts.fold<int>(
    0,
    (total, part) =>
        total + part.hits.values.fold<int>(0, (n, h) => n + h.errors),
  );
  int get similarity => (100 * (1 - errors / _length)).round();
  late final Rect? bounds = parts
      .map((p) => p.bounds)
      .nonNulls
      .fold<Rect?>(null, (a, b) => a?.expandToInclude(b) ?? b);

  bool get _phraseMatch => parts.first.hits.containsKey(_phrase);
  bool get _perfect => _phraseMatch && errors == 0;

  // Exact phrases, all words in one source, then matches across the page.
  // Fuzzy results follow exact matches. Break ties by spatial proximity.
  int compareTo(DocumentMatch other) {
    if (errors != other.errors) return errors.compareTo(other.errors);
    if (_phraseMatch != other._phraseMatch) return _phraseMatch ? -1 : 1;
    if (parts.length != other.parts.length) {
      return parts.length.compareTo(other.parts.length);
    }
    if (parts.length == 1) return 0;
    return bounds!.size.longestSide.compareTo(other.bounds!.size.longestSide);
  }
}

class _Query {
  final SearchMatcher phrase;
  final List<SearchMatcher> terms;
  final int length;

  _Query._(this.phrase, this.terms, this.length);

  factory _Query(String raw, SearchOptions options, {bool ink = false}) {
    const quotes = {'"': '"', '“': '”', '„': '“', '«': '»'};
    final quoted = raw.length >= 2 && quotes[raw[0]] == raw[raw.length - 1];
    final text = quoted ? raw.substring(1, raw.length - 1).trim() : raw;
    final split =
        !quoted && text.runes.length <= 128 && text.contains(RegExp(r'\s'));
    SearchMatcher matcher(String s, {bool fuzzy = true}) => SearchMatcher(
      s,
      caseSensitive: options.caseSensitive,
      ignoreAccents: options.ignoreAccents,
      fuzzy: fuzzy && !quoted && options.fuzzy && (ink || options.allText),
      normalize: options.normalize,
      tolerancePercent: options.tolerancePercent,
    );
    return _Query._(
      matcher(text, fuzzy: !split),
      split
          ? text.split(RegExp(r'\s+')).toSet().map((w) => matcher(w)).toList()
          : const [],
      text.runes.length,
    );
  }

  _Hits match(String text) {
    final full = phrase.best(text);
    if (full != null) return {_phrase: full};
    if (terms.isEmpty) return const {};
    // Prefer exact and longer occurrences before matching shared prefixes.
    final candidates = [
      for (final (i, term) in terms.indexed)
        if (term.best(text) case final hit?) (i, hit),
    ];
    candidates.sort((a, b) {
      final diff = a.$2.errors - b.$2.errors;
      return diff != 0
          ? diff
          : (b.$2.end - b.$2.start) - (a.$2.end - a.$2.start);
    });
    final hits = <int, SearchHit>{};
    bool available(int start, int end) =>
        hits.values.every((h) => h.end <= start || end <= h.start);
    for (final (i, hit) in candidates) {
      if (available(hit.start, hit.end)) {
        hits[i] = hit;
        continue;
      }
      // e.g. "test testing" should also find "testing and test".
      for (final other in terms[i].allMatches(text)) {
        if (!available(other.start, other.end)) continue;
        final alt = terms[i].best(other.group(0)!);
        if (alt == null ||
            (hits.containsKey(i) && alt.errors >= hits[i]!.errors)) {
          continue;
        }
        hits[i] = SearchHit(other.start, other.end, alt.errors, alt.similarity);
        if (alt.errors == 0) break;
      }
    }
    return hits;
  }
}

// Keep one set of matching lines per page. Never build a Cartesian product
// of occurrences when common words appear hundreds of times.
class _PageMatch {
  final _best = <int, List<SearchFragment>>{};

  void add(SearchFragment part) {
    for (final entry in part.hits.entries) {
      final choices = _best[entry.key] ??= [];
      if (choices.isNotEmpty) {
        final cost = choices.first.hits[entry.key]!.errors;
        if (entry.value.errors > cost) continue;
        if (entry.value.errors < cost) choices.clear();
      }
      choices.add(part);
    }
  }

  DocumentMatch? best(_Query query) {
    if (_best.length < query.terms.length) return null;
    // Use the least frequent term as a spatial anchor for tied occurrences.
    final center = _best.values
        .reduce((a, b) => a.length <= b.length ? a : b)
        .first
        .bounds!
        .center;
    double distance(SearchFragment p) =>
        (p.bounds!.center - center).distanceSquared;
    final grouped = <SearchFragment, _Hits>{};
    for (var i = 0; i < query.terms.length; i++) {
      final source = _best[i]!.reduce(
        (a, b) => distance(a) <= distance(b) ? a : b,
      );
      (grouped[source] ??= {})[i] = source.hits[i]!;
    }
    if (grouped.length < 2) return null; // Already a single source result.
    return DocumentMatch._([
      for (final e in grouped.entries)
        SearchFragment(e.value, result: e.key.result, line: e.key.line),
    ], query.length);
  }
}

void _insert(List<DocumentMatch> results, DocumentMatch candidate) {
  final before = results.indexWhere((r) => candidate.compareTo(r) < 0);
  if (before == -1) {
    if (results.length < _limit) results.add(candidate);
    return;
  }
  results.insert(before, candidate);
  if (results.length > _limit) results.removeLast();
}

/// Reuse text matches while the handwriting index is still growing. Page
/// membership and bounds must always come from the current index snapshot.
class SearchResults {
  final List<DocumentMatch> _complete = [];
  final List<SearchFragment> _partial = [];
  final Map<String, _Hits> _ink = {};
  final _Query _query;
  final bool _includeInk;

  SearchResults(String query, SearchOptions options)
    : _query = _Query(query, options, ink: true),
      _includeInk = options.mode != IndexMode.disabled;

  bool _full(List<DocumentMatch> results) =>
      results.length == _limit && results.last._perfect;

  void _add(
    SearchFragment part,
    List<DocumentMatch> results,
    void Function(SearchFragment) partial,
  ) {
    final phrase = part.hits.containsKey(_phrase);
    if (phrase || part.hits.length == _query.terms.length) {
      final match = DocumentMatch._([part], _query.length);
      _insert(results, match);
      if (phrase || match.errors == 0) return;
    }
    if (part.line != null || part.result is ElementResult) {
      partial(part);
    }
  }

  List<DocumentMatch> merge(Iterable<IndexedLine> lines) {
    if (_full(_complete)) return _complete;
    final results = [..._complete];
    final pages = <String, _PageMatch>{};
    void collect(SearchFragment part) =>
        (pages[part.page!] ??= _PageMatch()).add(part);
    _partial.forEach(collect);
    if (_includeInk) {
      for (final line in lines) {
        if (_full(results)) return results;
        final hits = _ink.putIfAbsent(line.text, () => _query.match(line.text));
        if (hits.isNotEmpty) {
          _add(SearchFragment(hits, line: line), results, collect);
        }
      }
    }
    for (final page in pages.values) {
      if (page.best(_query) case final match?) _insert(results, match);
    }
    return results;
  }
}

Future<SearchResults> searchDocument(
  NoteData data,
  String currentPage,
  DocumentPage page,
  String query,
  SearchOptions options,
  List<String> indexedText,
) => compute((request) async {
  final (data, currentPage, page, query, options, indexedText) = request;
  final typed = _Query(query, options);
  final result = SearchResults(query, options);
  // A multi-word query needs partial matches from separate labels.
  final Pattern filter = typed.terms.isEmpty ? typed.phrase : '';
  final clock = Stopwatch()..start();
  for (final item in data.search(filter, currentPage, page)) {
    final hits = typed.match(_text(item));
    if (hits.isNotEmpty) {
      result._add(
        SearchFragment(hits, result: item),
        result._complete,
        result._partial.add,
      );
      if (result._full(result._complete)) return result;
    }
    if (kIsWeb && clock.elapsedMilliseconds >= 8) {
      await Future<void>.delayed(Duration.zero);
      clock.reset();
    }
  }
  for (final text in indexedText) {
    result._ink.putIfAbsent(text, () => result._query.match(text));
    if (kIsWeb && clock.elapsedMilliseconds >= 8) {
      await Future<void>.delayed(Duration.zero);
      clock.reset();
    }
  }
  return result;
}, (data, currentPage, page, query, options, indexedText));
