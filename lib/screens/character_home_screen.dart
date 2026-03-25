import 'package:flutter/material.dart';

import '../models/domain.dart';
import '../services/rules_service.dart';
import '../widgets/section_card.dart';

class CharacterHomeScreen extends StatefulWidget {
  const CharacterHomeScreen({
    super.key,
    required this.character,
    required this.derived,
    required this.onChanged,
    required this.onReset,
  });

  final CharacterSheet character;
  final CharacterDerivedData derived;
  final ValueChanged<CharacterSheet> onChanged;
  final VoidCallback onReset;

  @override
  State<CharacterHomeScreen> createState() => _CharacterHomeScreenState();
}

class _CharacterHomeScreenState extends State<CharacterHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _OverviewTab(character: widget.character, derived: widget.derived, onChanged: widget.onChanged),
      _SkillsTab(character: widget.character, derived: widget.derived, onChanged: widget.onChanged),
      _EquipmentTab(character: widget.character, onChanged: widget.onChanged),
      _NotesTab(character: widget.character, onChanged: widget.onChanged),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.character.name),
        actions: <Widget>[
          IconButton(onPressed: widget.onReset, icon: const Icon(Icons.delete_outline), tooltip: 'Reset scheda'),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(icon: Icon(Icons.badge_outlined), label: 'Scheda'),
          NavigationDestination(icon: Icon(Icons.psychology_outlined), label: 'Abilita'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Equip'),
          NavigationDestination(icon: Icon(Icons.note_alt_outlined), label: 'Note'),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.character,
    required this.derived,
    required this.onChanged,
  });

  final CharacterSheet character;
  final CharacterDerivedData derived;
  final ValueChanged<CharacterSheet> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          title: 'Identita',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('${derived.race.name} ${derived.characterClass.name} di livello ${character.level}'),
              const SizedBox(height: 8),
              Text('Velocita: ${derived.speed} m'),
              Text('Punti abilita: ${derived.spentSkillPoints}/${derived.availableSkillPoints}'),
            ],
          ),
        ),
        SectionCard(
          title: 'Caratteristiche',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: abilityOrder.map((ability) {
              final score = derived.totalAbilities[ability] ?? 10;
              final modifier = derived.abilityModifiers[ability] ?? 0;
              return SizedBox(
                width: 110,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(abilityLabels[ability] ?? ability),
                        const SizedBox(height: 6),
                        Text('$score', style: Theme.of(context).textTheme.headlineSmall),
                        Text(modifier >= 0 ? '+$modifier' : '$modifier'),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SectionCard(
          title: 'Combattimento',
          child: Column(
            children: <Widget>[
              _ValueRow(label: 'HP massimi', value: '${derived.maxHp}'),
              _ValueRow(label: 'HP correnti', value: '${character.currentHp}'),
              _ValueRow(label: 'Classe Armatura', value: '${derived.armorClass}'),
              _ValueRow(label: 'Iniziativa', value: _formatSigned(derived.initiative)),
              _ValueRow(label: 'BAB', value: _formatSigned(derived.baseAttackBonus)),
              _ValueRow(label: 'Tempra', value: _formatSigned(derived.fortitudeSave)),
              _ValueRow(label: 'Riflessi', value: _formatSigned(derived.reflexSave)),
              _ValueRow(label: 'Volonta', value: _formatSigned(derived.willSave)),
              const SizedBox(height: 12),
              _IntField(
                label: 'Aggiorna HP correnti',
                initialValue: character.currentHp,
                onChanged: (value) => onChanged(character.copyWith(currentHp: value)),
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Bonus difesa manuali',
          child: Column(
            children: <Widget>[
              _IntField(label: 'Bonus armatura', initialValue: character.armorBonus, onChanged: (value) => onChanged(character.copyWith(armorBonus: value))),
              _IntField(label: 'Bonus scudo', initialValue: character.shieldBonus, onChanged: (value) => onChanged(character.copyWith(shieldBonus: value))),
              _IntField(label: 'Armatura naturale', initialValue: character.naturalArmorBonus, onChanged: (value) => onChanged(character.copyWith(naturalArmorBonus: value))),
              _IntField(label: 'Bonus deviazione', initialValue: character.deflectionBonus, onChanged: (value) => onChanged(character.copyWith(deflectionBonus: value))),
              _IntField(label: 'Bonus CA vari', initialValue: character.miscAcBonus, onChanged: (value) => onChanged(character.copyWith(miscAcBonus: value))),
              _IntField(label: 'Bonus iniziativa vari', initialValue: character.miscInitiativeBonus, onChanged: (value) => onChanged(character.copyWith(miscInitiativeBonus: value))),
            ],
          ),
        ),
      ],
    );
  }

  String _formatSigned(int value) => value >= 0 ? '+$value' : '$value';
}

class _SkillsTab extends StatelessWidget {
  const _SkillsTab({
    required this.character,
    required this.derived,
    required this.onChanged,
  });

  final CharacterSheet character;
  final CharacterDerivedData derived;
  final ValueChanged<CharacterSheet> onChanged;

  @override
  Widget build(BuildContext context) {
    final skills = derived.skills.values.toList()..sort((a, b) => a.definition.name.compareTo(b.definition.name));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          title: 'Punti abilita',
          child: Text('Spesi ${derived.spentSkillPoints} su ${derived.availableSkillPoints} disponibili al livello corrente.'),
        ),
        ...skills.map((skill) {
          final entry = character.skillEntries[skill.definition.id] ?? const SkillEntry(ranks: 0, miscBonus: 0);
          return SectionCard(
            title: skill.definition.name,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${skill.isClassSkill ? "Abilita di classe" : "Abilita fuori classe"} - ${abilityLabels[skill.definition.keyAbility]}'),
                if (skill.definition.trainedOnly)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Richiede addestramento'),
                  ),
                const SizedBox(height: 12),
                _IntField(
                  label: 'Gradi',
                  initialValue: entry.ranks,
                  onChanged: (value) {
                    final updated = Map<String, SkillEntry>.from(character.skillEntries);
                    updated[skill.definition.id] = entry.copyWith(ranks: value);
                    onChanged(character.copyWith(skillEntries: updated));
                  },
                ),
                _IntField(
                  label: 'Bonus vari',
                  initialValue: entry.miscBonus,
                  onChanged: (value) {
                    final updated = Map<String, SkillEntry>.from(character.skillEntries);
                    updated[skill.definition.id] = entry.copyWith(miscBonus: value);
                    onChanged(character.copyWith(skillEntries: updated));
                  },
                ),
                Text('Totale: ${skill.total >= 0 ? "+${skill.total}" : skill.total}'),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _EquipmentTab extends StatelessWidget {
  const _EquipmentTab({
    required this.character,
    required this.onChanged,
  });

  final CharacterSheet character;
  final ValueChanged<CharacterSheet> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          title: 'Equipaggiamento',
          child: Column(
            children: <Widget>[
              _StringField(label: 'Arma principale', initialValue: character.weapon, onChanged: (value) => onChanged(character.copyWith(weapon: value))),
              _StringField(label: 'Armatura', initialValue: character.armor, onChanged: (value) => onChanged(character.copyWith(armor: value))),
              _StringField(label: 'Scudo', initialValue: character.shield, onChanged: (value) => onChanged(character.copyWith(shield: value))),
            ],
          ),
        ),
        SectionCard(
          title: 'Oggetti',
          child: _MultilineListField(
            label: 'Un oggetto per riga',
            initialItems: character.items,
            onChanged: (items) => onChanged(character.copyWith(items: items)),
          ),
        ),
        SectionCard(
          title: 'Monete',
          child: Column(
            children: <Widget>[
              _IntField(label: 'CP', initialValue: character.money['cp'] ?? 0, onChanged: (value) => onChanged(character.copyWith(money: <String, int>{...character.money, 'cp': value}))),
              _IntField(label: 'SP', initialValue: character.money['sp'] ?? 0, onChanged: (value) => onChanged(character.copyWith(money: <String, int>{...character.money, 'sp': value}))),
              _IntField(label: 'GP', initialValue: character.money['gp'] ?? 0, onChanged: (value) => onChanged(character.copyWith(money: <String, int>{...character.money, 'gp': value}))),
              _IntField(label: 'PP', initialValue: character.money['pp'] ?? 0, onChanged: (value) => onChanged(character.copyWith(money: <String, int>{...character.money, 'pp': value}))),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab({
    required this.character,
    required this.onChanged,
  });

  final CharacterSheet character;
  final ValueChanged<CharacterSheet> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          title: 'Talenti',
          child: _MultilineListField(
            label: 'Un talento per riga',
            initialItems: character.feats,
            onChanged: (items) => onChanged(character.copyWith(feats: items)),
          ),
        ),
        SectionCard(
          title: 'Tratti o capacita',
          child: _MultilineListField(
            label: 'Un elemento per riga',
            initialItems: character.traits,
            onChanged: (items) => onChanged(character.copyWith(traits: items)),
          ),
        ),
        SectionCard(
          title: 'Note libere',
          child: _MultilineListField(
            label: 'Una nota per riga',
            initialItems: character.notes,
            onChanged: (items) => onChanged(character.copyWith(notes: items)),
          ),
        ),
      ],
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          Text(value),
        ],
      ),
    );
  }
}

class _IntField extends StatelessWidget {
  const _IntField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  final String label;
  final int initialValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: '$initialValue',
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (value) {
          final parsed = int.tryParse(value);
          if (parsed != null) {
            onChanged(parsed);
          }
        },
      ),
    );
  }
}

class _StringField extends StatelessWidget {
  const _StringField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: onChanged,
      ),
    );
  }
}

class _MultilineListField extends StatefulWidget {
  const _MultilineListField({
    required this.label,
    required this.initialItems,
    required this.onChanged,
  });

  final String label;
  final List<String> initialItems;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_MultilineListField> createState() => _MultilineListFieldState();
}

class _MultilineListFieldState extends State<_MultilineListField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialItems.join('\n'));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      minLines: 4,
      maxLines: 8,
      decoration: InputDecoration(labelText: widget.label, border: const OutlineInputBorder()),
      onChanged: (value) {
        widget.onChanged(
          value
              .split('\n')
              .map((entry) => entry.trim())
              .where((entry) => entry.isNotEmpty)
              .toList(),
        );
      },
    );
  }
}
