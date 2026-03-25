import '../models/domain.dart';

class RulesService {
  const RulesService();

  CharacterDerivedData derive(CharacterSheet character, AppConfig config) {
    final race = config.getRaceById(character.raceId);
    final characterClass = config.getClassById(character.classId);
    if (race == null || characterClass == null) {
      throw StateError('Race or class configuration missing.');
    }

    final totalAbilities = <String, int>{};
    final abilityModifiers = <String, int>{};

    for (final ability in abilityOrder) {
      final total = (character.abilityBaseScores[ability] ?? 10) + (race.abilityModifiers[ability] ?? 0);
      totalAbilities[ability] = total;
      abilityModifiers[ability] = modifierFromScore(total);
    }

    final maxHp = characterClass.hitDie + (abilityModifiers['con'] ?? 0);
    final armorClass = 10 +
        character.armorBonus +
        character.shieldBonus +
        character.naturalArmorBonus +
        character.deflectionBonus +
        character.miscAcBonus +
        (abilityModifiers['dex'] ?? 0);
    final initiative = (abilityModifiers['dex'] ?? 0) + character.miscInitiativeBonus;
    final baseAttackBonus = _baseAttackBonus(character.level, characterClass.baseAttackProgression);
    final fortitude = _saveBonus(character.level, characterClass.fortitudeSaveProgression) + (abilityModifiers['con'] ?? 0);
    final reflex = _saveBonus(character.level, characterClass.reflexSaveProgression) + (abilityModifiers['dex'] ?? 0);
    final will = _saveBonus(character.level, characterClass.willSaveProgression) + (abilityModifiers['wis'] ?? 0);
    final availableSkillPoints = _skillPointsAvailable(
      level: character.level,
      characterClass: characterClass,
      intelligenceModifier: abilityModifiers['int'] ?? 0,
      race: race,
    );
    final spentSkillPoints = character.skillEntries.values.fold<int>(0, (sum, entry) => sum + entry.ranks);

    final derivedSkills = <String, SkillComputedValue>{};
    for (final skill in config.skills) {
      final entry = character.skillEntries[skill.id] ?? const SkillEntry(ranks: 0, miscBonus: 0);
      derivedSkills[skill.id] = SkillComputedValue(
        definition: skill,
        entry: entry,
        isClassSkill: characterClass.classSkills.contains(skill.id),
        total: entry.ranks + entry.miscBonus + (abilityModifiers[skill.keyAbility] ?? 0),
      );
    }

    return CharacterDerivedData(
      race: race,
      characterClass: characterClass,
      totalAbilities: totalAbilities,
      abilityModifiers: abilityModifiers,
      maxHp: maxHp < 1 ? 1 : maxHp,
      armorClass: armorClass,
      initiative: initiative,
      baseAttackBonus: baseAttackBonus,
      fortitudeSave: fortitude,
      reflexSave: reflex,
      willSave: will,
      speed: race.speed,
      availableSkillPoints: availableSkillPoints,
      spentSkillPoints: spentSkillPoints,
      skills: derivedSkills,
    );
  }

  int modifierFromScore(int score) => ((score - 10) / 2).floor();

  int _baseAttackBonus(int level, String progression) {
    switch (progression) {
      case 'full':
        return level;
      case 'medium':
        return (level * 0.75).floor();
      default:
        return (level * 0.5).floor();
    }
  }

  int _saveBonus(int level, String progression) {
    switch (progression) {
      case 'good':
        return 2 + (level / 2).floor();
      default:
        return (level / 3).floor();
    }
  }

  int _skillPointsAvailable({
    required int level,
    required CharacterClass characterClass,
    required int intelligenceModifier,
    required Race race,
  }) {
    final perLevel = characterClass.baseSkillPoints + intelligenceModifier + race.extraSkillPointsPerLevel;
    final normalizedPerLevel = perLevel < 1 ? 1 : perLevel;
    return level == 1 ? normalizedPerLevel * 4 : normalizedPerLevel * level;
  }
}

class CharacterDerivedData {
  const CharacterDerivedData({
    required this.race,
    required this.characterClass,
    required this.totalAbilities,
    required this.abilityModifiers,
    required this.maxHp,
    required this.armorClass,
    required this.initiative,
    required this.baseAttackBonus,
    required this.fortitudeSave,
    required this.reflexSave,
    required this.willSave,
    required this.speed,
    required this.availableSkillPoints,
    required this.spentSkillPoints,
    required this.skills,
  });

  final Race race;
  final CharacterClass characterClass;
  final Map<String, int> totalAbilities;
  final Map<String, int> abilityModifiers;
  final int maxHp;
  final int armorClass;
  final int initiative;
  final int baseAttackBonus;
  final int fortitudeSave;
  final int reflexSave;
  final int willSave;
  final int speed;
  final int availableSkillPoints;
  final int spentSkillPoints;
  final Map<String, SkillComputedValue> skills;
}

class SkillComputedValue {
  const SkillComputedValue({
    required this.definition,
    required this.entry,
    required this.isClassSkill,
    required this.total,
  });

  final SkillDefinition definition;
  final SkillEntry entry;
  final bool isClassSkill;
  final int total;
}
