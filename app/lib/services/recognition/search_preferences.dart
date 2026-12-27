import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'search_preferences.freezed.dart';
part 'search_preferences.g.dart';

enum IndexMode { disabled, onDemand, automatic }

@freezed
@JsonSerializable()
class const SearchOptions({
  @JsonKey(unknownEnumValue: IndexMode.onDemand)
  final IndexMode mode = IndexMode.onDemand,
  @JsonKey(readValue: _readFlag) final bool caseSensitive = false,
  @JsonKey(readValue: _readFlag) final bool ignoreAccents = false,
  @JsonKey(readValue: _readFlag) final bool fuzzy = true,
  @JsonKey(readValue: _readFlag) final bool normalize = true,
  @JsonKey(readValue: _readFlag) final bool allText = false,
  @JsonKey(fromJson: _readTolerance) final int? tolerancePercent,
}) with _$SearchOptions {
  static const tolerances = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50];

  static SearchOptions fromJson(Map<String, dynamic> json) =>
      _$SearchOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$SearchOptionsToJson(this);
}

// Ignore a damaged field without resetting the other preferences.
bool? _readFlag(Map json, String key) => json[key] is bool ? json[key] : null;

int? _readTolerance(Object? value) =>
    value is int && SearchOptions.tolerances.contains(value) ? value : null;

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
