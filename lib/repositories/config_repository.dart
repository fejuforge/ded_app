import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/domain.dart';

class ConfigRepository {
  Future<AppConfig> load() async {
    final racesRaw = await rootBundle.loadString('assets/config/races.json');
    final classesRaw = await rootBundle.loadString('assets/config/classes.json');
    final skillsRaw = await rootBundle.loadString('assets/config/skills.json');

    final racesJson = jsonDecode(racesRaw) as Map<String, dynamic>;
    final classesJson = jsonDecode(classesRaw) as Map<String, dynamic>;
    final skillsJson = jsonDecode(skillsRaw) as Map<String, dynamic>;

    return AppConfig(
      version: 1,
      races: (racesJson['races'] as List<dynamic>)
          .map((entry) => Race.fromJson(entry as Map<String, dynamic>))
          .toList(),
      classes: (classesJson['classes'] as List<dynamic>)
          .map((entry) => CharacterClass.fromJson(entry as Map<String, dynamic>))
          .toList(),
      skills: (skillsJson['skills'] as List<dynamic>)
          .map((entry) => SkillDefinition.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }
}
