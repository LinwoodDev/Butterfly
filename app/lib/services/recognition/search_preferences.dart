import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IndexMode { disabled, onDemand, automatic }

class const SearchOptions({
  final IndexMode mode = IndexMode.onDemand,
  final bool caseSensitive = false,
  final bool fuzzy = true,
  final bool normalize = true,
  final bool allText = false,
  final int? tolerancePercent,
}) {
  static const tolerances = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50];

  // Null selects automatic tolerance. Omission preserves a manual setting.
  static const _unchanged = -1;

  SearchOptions copyWith({
    IndexMode? mode,
    bool? caseSensitive,
    bool? fuzzy,
    bool? normalize,
    bool? allText,
    int? tolerancePercent = _unchanged,
  }) => SearchOptions(
    mode: mode ?? this.mode,
    caseSensitive: caseSensitive ?? this.caseSensitive,
    fuzzy: fuzzy ?? this.fuzzy,
    normalize: normalize ?? this.normalize,
    allText: allText ?? this.allText,
    tolerancePercent: tolerancePercent == _unchanged
        ? this.tolerancePercent
        : tolerancePercent,
  );

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'caseSensitive': caseSensitive,
    'fuzzy': fuzzy,
    'normalize': normalize,
    'allText': allText,
    'tolerancePercent': tolerancePercent,
  };

  static SearchOptions fromJson(Map<String, dynamic> json) {
    final tolerance = json['tolerancePercent'];
    return SearchOptions(
      mode:
          IndexMode.values.where((m) => m.name == json['mode']).firstOrNull ??
          IndexMode.onDemand,
      caseSensitive: json['caseSensitive'] == true,
      fuzzy: json['fuzzy'] != false,
      normalize: json['normalize'] != false,
      allText: json['allText'] == true,
      tolerancePercent: tolerance is int && tolerances.contains(tolerance)
          ? tolerance
          : null,
    );
  }
}

/// Device-local search defaults. Never store queries or recognized text here.
class SearchPreferences extends ValueNotifier<SearchOptions> {
  SearchPreferences() : super(const SearchOptions());

  static final instance = SearchPreferences();
  static const _key = 'search_options';
  int _revision = 0;

  Future<void> load() async {
    final revision = _revision;
    final prefs = await SharedPreferences.getInstance();
    if (revision != _revision) return;
    final raw = prefs.get(_key);
    if (raw is! String) return;
    try {
      final options = jsonDecode(raw);
      if (options is Map<String, dynamic>) {
        value = SearchOptions.fromJson(options);
      }
    } on FormatException {
      // Keep the defaults if local preferences were damaged.
    }
  }

  Future<void> update(SearchOptions options) async {
    final revision = ++_revision;
    value = options;
    final prefs = await SharedPreferences.getInstance();
    if (revision == _revision) await prefs.setString(_key, jsonEncode(options));
  }
}
