import 'package:flutter/material.dart';

import '../models/domain.dart';

class CreateCharacterScreen extends StatefulWidget {
  const CreateCharacterScreen({
    super.key,
    required this.config,
    required this.onSave,
  });

  final AppConfig config;
  final ValueChanged<CharacterSheet> onSave;

  @override
  State<CreateCharacterScreen> createState() => _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends State<CreateCharacterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _levelController = TextEditingController(text: '1');
  final Map<String, TextEditingController> _abilityControllers = <String, TextEditingController>{};

  late String _selectedRaceId;
  late String _selectedClassId;

  @override
  void initState() {
    super.initState();
    _selectedRaceId = widget.config.races.first.id;
    _selectedClassId = widget.config.classes.first.id;
    for (final ability in abilityOrder) {
      _abilityControllers[ability] = TextEditingController(text: '10');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    for (final controller in _abilityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.onSave(
      CharacterSheet.empty().copyWith(
        name: _nameController.text.trim(),
        level: int.parse(_levelController.text),
        raceId: _selectedRaceId,
        classId: _selectedClassId,
        abilityBaseScores: <String, int>{
          for (final ability in abilityOrder) ability: int.parse(_abilityControllers[ability]!.text),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo personaggio')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome personaggio',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Inserisci un nome.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedRaceId,
              decoration: const InputDecoration(
                labelText: 'Razza',
                border: OutlineInputBorder(),
              ),
              items: widget.config.races
                  .map((race) => DropdownMenuItem<String>(value: race.id, child: Text(race.name)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedRaceId = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedClassId,
              decoration: const InputDecoration(
                labelText: 'Classe',
                border: OutlineInputBorder(),
              ),
              items: widget.config.classes
                  .map((item) => DropdownMenuItem<String>(value: item.id, child: Text(item.name)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedClassId = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _levelController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Livello',
                border: OutlineInputBorder(),
              ),
              validator: _validateNumber,
            ),
            const SizedBox(height: 24),
            Text('Caratteristiche base', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...abilityOrder.map(
              (ability) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _abilityControllers[ability],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: abilityLabels[ability],
                    border: const OutlineInputBorder(),
                  ),
                  validator: _validateNumber,
                ),
              ),
            ),
            FilledButton(onPressed: _submit, child: const Text('Crea scheda')),
          ],
        ),
      ),
    );
  }

  String? _validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obbligatorio.';
    }
    final parsed = int.tryParse(value);
    if (parsed == null) {
      return 'Numero non valido.';
    }
    if (parsed < 1) {
      return 'Inserisci un valore maggiore di zero.';
    }
    return null;
  }
}
