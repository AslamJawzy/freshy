import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';


class LocalStorage {
  final SharedPreferences prefs;
  LocalStorage(this.prefs);

  Future<void> saveJson(String key, Object value) =>
      prefs.setString(key, jsonEncode(value));

  /// Returns the saved JSON, or null if nothing is saved yet.
  dynamic readJson(String key) {
    final text = prefs.getString(key);
    if (text == null) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null; // broken data -> treat as empty
    }
  }

  Future<void> remove(String key) => prefs.remove(key);

  bool getBool(String key) => prefs.getBool(key) ?? false;
  Future<void> setBool(String key, bool value) => prefs.setBool(key, value);

  List<String> getList(String key) => prefs.getStringList(key) ?? [];
  Future<void> setList(String key, List<String> value) =>
      prefs.setStringList(key, value);
}
