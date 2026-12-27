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

  test(
    'changing case preserves manual tolerance until reset to auto',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SearchPreferences();
      await preferences.update(const SearchOptions(tolerancePercent: 20));
      await preferences.update(preferences.value.copyWith(caseSensitive: true));
      final reopened = SearchPreferences();
      await reopened.load();
      expect(reopened.value.tolerancePercent, 20);
      await reopened.update(reopened.value.copyWith(tolerancePercent: null));
      await preferences.load();
      expect(preferences.value.tolerancePercent, isNull);
      expect(preferences.value.caseSensitive, isTrue);
    },
  );
}
