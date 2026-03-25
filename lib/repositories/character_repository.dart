import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/domain.dart';

class CharacterRepository {
  static const _storageKey = 'character_json';

  Future<CharacterSheet?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    return CharacterSheet.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(CharacterSheet character) async {
    final preferences = await SharedPreferences.getInstance();
    final encoder = const JsonEncoder.withIndent('  ');
    await preferences.setString(_storageKey, encoder.convert(character.toJson()));
  }

  Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storageKey);
  }
}
