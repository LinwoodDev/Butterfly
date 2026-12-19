import 'dart:convert';

import 'package:keybinder/keybinder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesKeybinderStore implements KeybinderStore {
  static const String _key = 'keybinder_shortcuts';
  final bool Function(String id) isDefault;

  const SharedPreferencesKeybinderStore({required this.isDefault});

  @override
  Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> save(String data) async {
    // Keybinder serializes every binding, including unchanged defaults.
    final overrides = jsonDecode(data) as Map<String, dynamic>;
    overrides.removeWhere((id, _) => isDefault(id));
    final prefs = await SharedPreferences.getInstance();
    if (overrides.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, jsonEncode(overrides));
    }
  }
}
