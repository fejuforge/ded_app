const List<String> abilityOrder = <String>[
  'str',
  'dex',
  'con',
  'int',
  'wis',
  'cha',
];

const Map<String, String> abilityLabels = <String, String>{
  'str': 'Forza',
  'dex': 'Destrezza',
  'con': 'Costituzione',
  'int': 'Intelligenza',
  'wis': 'Saggezza',
  'cha': 'Carisma',
};

class Race {
  const Race({
    required this.id,
    required this.name,
    required this.size,
    required this.speed,
    required this.abilityModifiers,
    required this.extraFeatAtLevel1,
    required this.extraSkillPointsPerLevel,
    required this.notes,
  });

  final String id;
  final String name;
  final String size;
  final int speed;
  final Map<String, int> abilityModifiers;
  final bool extraFeatAtLevel1;
  final int extraSkillPointsPerLevel;
  final List<String> notes;

  factory Race.fromJson(Map<String, dynamic> json) {
    return Race(
      id: json['id'] as String,
      name: json['name'] as String,
      size: json['size'] as String,
      speed: json['speed'] as int,
      abilityModifiers: (json['ability_modifiers'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value as int),
      ),
      extraFeatAtLevel1: json['extra_feat_at_level_1'] as bool? ?? false,
      extraSkillPointsPerLevel: json['extra_skill_points_per_level'] as int? ?? 0,
      notes: (json['notes'] as List<dynamic>? ?? const <dynamic>[])
          .map((entry) => entry as String)
          .toList(),
    );
  }
}

class CharacterClass {
  const CharacterClass({
    required this.id,
    required this.name,
    required this.hitDie,
    required this.baseSkillPoints,
    required this.classSkills,
    required this.baseAttackProgression,
    required this.fortitudeSaveProgression,
    required this.reflexSaveProgression,
    required this.willSaveProgression,
    required this.proficiencies,
    required this.notes,
  });

  final String id;
  final String name;
  final int hitDie;
  final int baseSkillPoints;
  final List<String> classSkills;
  final String baseAttackProgression;
  final String fortitudeSaveProgression;
  final String reflexSaveProgression;
  final String willSaveProgression;
  final Map<String, List<String>> proficiencies;
  final List<String> notes;

  factory CharacterClass.fromJson(Map<String, dynamic> json) {
    final proficienciesJson = json['proficiencies'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return CharacterClass(
      id: json['id'] as String,
      name: json['name'] as String,
      hitDie: json['hit_die'] as int,
      baseSkillPoints: json['base_skill_points'] as int,
      classSkills: (json['class_skills'] as List<dynamic>? ?? const <dynamic>[])
          .map((entry) => entry as String)
          .toList(),
      baseAttackProgression: json['base_attack_progression'] as String,
      fortitudeSaveProgression: json['fortitude_save_progression'] as String,
      reflexSaveProgression: json['reflex_save_progression'] as String,
      willSaveProgression: json['will_save_progression'] as String,
      proficiencies: proficienciesJson.map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((entry) => entry as String).toList(),
        ),
      ),
      notes: (json['notes'] as List<dynamic>? ?? const <dynamic>[])
          .map((entry) => entry as String)
          .toList(),
    );
  }
}

class SkillDefinition {
  const SkillDefinition({
    required this.id,
    required this.name,
    required this.keyAbility,
    required this.armorCheckPenalty,
    required this.trainedOnly,
  });

  final String id;
  final String name;
  final String keyAbility;
  final bool armorCheckPenalty;
  final bool trainedOnly;

  factory SkillDefinition.fromJson(Map<String, dynamic> json) {
    return SkillDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      keyAbility: json['key_ability'] as String,
      armorCheckPenalty: json['armor_check_penalty'] as bool? ?? false,
      trainedOnly: json['trained_only'] as bool? ?? false,
    );
  }
}

class AppConfig {
  const AppConfig({
    required this.version,
    required this.races,
    required this.classes,
    required this.skills,
  });

  final int version;
  final List<Race> races;
  final List<CharacterClass> classes;
  final List<SkillDefinition> skills;

  Race? getRaceById(String id) {
    for (final race in races) {
      if (race.id == id) {
        return race;
      }
    }
    return null;
  }

  CharacterClass? getClassById(String id) {
    for (final item in classes) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }
}

class CharacterSheet {
  CharacterSheet({
    required this.name,
    required this.level,
    required this.raceId,
    required this.classId,
    required this.experience,
    required this.alignment,
    required this.playerNotes,
    required this.abilityBaseScores,
    required this.currentHp,
    required this.temporaryHp,
    required this.damage,
    required this.armorBonus,
    required this.shieldBonus,
    required this.naturalArmorBonus,
    required this.deflectionBonus,
    required this.miscAcBonus,
    required this.miscInitiativeBonus,
    required this.skillEntries,
    required this.weapon,
    required this.armor,
    required this.shield,
    required this.items,
    required this.money,
    required this.feats,
    required this.traits,
    required this.notes,
  });

  factory CharacterSheet.empty() {
    return CharacterSheet(
      name: '',
      level: 1,
      raceId: 'human',
      classId: 'fighter',
      experience: 0,
      alignment: '',
      playerNotes: '',
      abilityBaseScores: <String, int>{
        'str': 10,
        'dex': 10,
        'con': 10,
        'int': 10,
        'wis': 10,
        'cha': 10,
      },
      currentHp: 0,
      temporaryHp: 0,
      damage: 0,
      armorBonus: 0,
      shieldBonus: 0,
      naturalArmorBonus: 0,
      deflectionBonus: 0,
      miscAcBonus: 0,
      miscInitiativeBonus: 0,
      skillEntries: <String, SkillEntry>{},
      weapon: '',
      armor: '',
      shield: '',
      items: <String>[],
      money: <String, int>{'cp': 0, 'sp': 0, 'gp': 0, 'pp': 0},
      feats: <String>[],
      traits: <String>[],
      notes: <String>[],
    );
  }

  final String name;
  final int level;
  final String raceId;
  final String classId;
  final int experience;
  final String alignment;
  final String playerNotes;
  final Map<String, int> abilityBaseScores;
  final int currentHp;
  final int temporaryHp;
  final int damage;
  final int armorBonus;
  final int shieldBonus;
  final int naturalArmorBonus;
  final int deflectionBonus;
  final int miscAcBonus;
  final int miscInitiativeBonus;
  final Map<String, SkillEntry> skillEntries;
  final String weapon;
  final String armor;
  final String shield;
  final List<String> items;
  final Map<String, int> money;
  final List<String> feats;
  final List<String> traits;
  final List<String> notes;

  CharacterSheet copyWith({
    String? name,
    int? level,
    String? raceId,
    String? classId,
    int? experience,
    String? alignment,
    String? playerNotes,
    Map<String, int>? abilityBaseScores,
    int? currentHp,
    int? temporaryHp,
    int? damage,
    int? armorBonus,
    int? shieldBonus,
    int? naturalArmorBonus,
    int? deflectionBonus,
    int? miscAcBonus,
    int? miscInitiativeBonus,
    Map<String, SkillEntry>? skillEntries,
    String? weapon,
    String? armor,
    String? shield,
    List<String>? items,
    Map<String, int>? money,
    List<String>? feats,
    List<String>? traits,
    List<String>? notes,
  }) {
    return CharacterSheet(
      name: name ?? this.name,
      level: level ?? this.level,
      raceId: raceId ?? this.raceId,
      classId: classId ?? this.classId,
      experience: experience ?? this.experience,
      alignment: alignment ?? this.alignment,
      playerNotes: playerNotes ?? this.playerNotes,
      abilityBaseScores: abilityBaseScores ?? this.abilityBaseScores,
      currentHp: currentHp ?? this.currentHp,
      temporaryHp: temporaryHp ?? this.temporaryHp,
      damage: damage ?? this.damage,
      armorBonus: armorBonus ?? this.armorBonus,
      shieldBonus: shieldBonus ?? this.shieldBonus,
      naturalArmorBonus: naturalArmorBonus ?? this.naturalArmorBonus,
      deflectionBonus: deflectionBonus ?? this.deflectionBonus,
      miscAcBonus: miscAcBonus ?? this.miscAcBonus,
      miscInitiativeBonus: miscInitiativeBonus ?? this.miscInitiativeBonus,
      skillEntries: skillEntries ?? this.skillEntries,
      weapon: weapon ?? this.weapon,
      armor: armor ?? this.armor,
      shield: shield ?? this.shield,
      items: items ?? this.items,
      money: money ?? this.money,
      feats: feats ?? this.feats,
      traits: traits ?? this.traits,
      notes: notes ?? this.notes,
    );
  }

  factory CharacterSheet.fromJson(Map<String, dynamic> json) {
    final character = json['character'] as Map<String, dynamic>;
    final abilityScores = json['ability_scores'] as Map<String, dynamic>;
    final baseScores = abilityScores['base'] as Map<String, dynamic>;
    final combat = json['combat'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final skills = json['skills'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final equipment = json['equipment'] as Map<String, dynamic>? ?? const <String, dynamic>{};

    return CharacterSheet(
      name: character['name'] as String? ?? '',
      level: character['level'] as int? ?? 1,
      raceId: character['race_id'] as String? ?? 'human',
      classId: character['class_id'] as String? ?? 'fighter',
      experience: character['experience'] as int? ?? 0,
      alignment: character['alignment'] as String? ?? '',
      playerNotes: character['player_notes'] as String? ?? '',
      abilityBaseScores: baseScores.map((key, value) => MapEntry(key, value as int)),
      currentHp: combat['current_hp'] as int? ?? 0,
      temporaryHp: combat['temporary_hp'] as int? ?? 0,
      damage: combat['damage'] as int? ?? 0,
      armorBonus: combat['armor_bonus'] as int? ?? 0,
      shieldBonus: combat['shield_bonus'] as int? ?? 0,
      naturalArmorBonus: combat['natural_armor_bonus'] as int? ?? 0,
      deflectionBonus: combat['deflection_bonus'] as int? ?? 0,
      miscAcBonus: combat['misc_ac_bonus'] as int? ?? 0,
      miscInitiativeBonus: combat['misc_initiative_bonus'] as int? ?? 0,
      skillEntries: skills.map(
        (key, value) => MapEntry(key, SkillEntry.fromJson(value as Map<String, dynamic>)),
      ),
      weapon: equipment['weapon'] as String? ?? '',
      armor: equipment['armor'] as String? ?? '',
      shield: equipment['shield'] as String? ?? '',
      items: (equipment['items'] as List<dynamic>? ?? const <dynamic>[]).map((item) => item as String).toList(),
      money: (equipment['money'] as Map<String, dynamic>? ?? const <String, dynamic>{}).map(
        (key, value) => MapEntry(key, value as int),
      ),
      feats: (json['feats'] as List<dynamic>? ?? const <dynamic>[]).map((item) => item as String).toList(),
      traits: (json['traits'] as List<dynamic>? ?? const <dynamic>[]).map((item) => item as String).toList(),
      notes: (json['notes'] as List<dynamic>? ?? const <dynamic>[]).map((item) => item as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'version': 1,
      'character': <String, dynamic>{
        'name': name,
        'level': level,
        'race_id': raceId,
        'class_id': classId,
        'experience': experience,
        'alignment': alignment,
        'player_notes': playerNotes,
      },
      'ability_scores': <String, dynamic>{'base': abilityBaseScores},
      'combat': <String, dynamic>{
        'current_hp': currentHp,
        'temporary_hp': temporaryHp,
        'damage': damage,
        'armor_bonus': armorBonus,
        'shield_bonus': shieldBonus,
        'natural_armor_bonus': naturalArmorBonus,
        'deflection_bonus': deflectionBonus,
        'misc_ac_bonus': miscAcBonus,
        'misc_initiative_bonus': miscInitiativeBonus,
      },
      'skills': skillEntries.map((key, value) => MapEntry(key, value.toJson())),
      'equipment': <String, dynamic>{
        'weapon': weapon,
        'armor': armor,
        'shield': shield,
        'items': items,
        'money': money,
      },
      'feats': feats,
      'traits': traits,
      'notes': notes,
    };
  }
}

class SkillEntry {
  const SkillEntry({
    required this.ranks,
    required this.miscBonus,
  });

  final int ranks;
  final int miscBonus;

  SkillEntry copyWith({
    int? ranks,
    int? miscBonus,
  }) {
    return SkillEntry(
      ranks: ranks ?? this.ranks,
      miscBonus: miscBonus ?? this.miscBonus,
    );
  }

  factory SkillEntry.fromJson(Map<String, dynamic> json) {
    return SkillEntry(
      ranks: json['ranks'] as int? ?? 0,
      miscBonus: json['misc_bonus'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'ranks': ranks,
      'misc_bonus': miscBonus,
    };
  }
}
