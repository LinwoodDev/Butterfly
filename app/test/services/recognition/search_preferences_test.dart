import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('changing indexing mode during load keeps the new choice', () async {
    SharedPreferences.setMockInitialValues({});
    final old = SearchPreferences();
    await old.update(const SearchOptions(mode: IndexMode.automatic));

    final preferences = SearchPreferences();
    final loading = preferences.load();
    await preferences.update(const SearchOptions(mode: IndexMode.disabled));
    await loading;
    expect(preferences.value.mode, IndexMode.disabled);
    final reopened = SearchPreferences();
    await reopened.load();
    expect(reopened.value.mode, IndexMode.disabled);
  });

  test('invalid fields fall back independently in saved options', () async {
    SharedPreferences.setMockInitialValues({
      'search_options': '{"mode":"unknown","caseSensitive":true,"fuzzy":"bad","tolerancePercent":17}',
    });
    final preferences = SearchPreferences();
    await preferences.load();
    const expected = SearchOptions(caseSensitive: true);
    expect(preferences.value, expected);
    final manual = expected.copyWith(ignoreAccents: true, tolerancePercent: 20);
    await preferences.update(manual.copyWith(tolerancePercent: null));
    final reopened = SearchPreferences();
    await reopened.load();
    expect(reopened.value, expected.copyWith(ignoreAccents: true));
  });
}
