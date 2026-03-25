import 'package:flutter/foundation.dart';

import '../models/domain.dart';
import '../repositories/character_repository.dart';
import '../repositories/config_repository.dart';
import 'rules_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required ConfigRepository configRepository,
    required CharacterRepository characterRepository,
    required RulesService rulesService,
  })  : _configRepository = configRepository,
        _characterRepository = characterRepository,
        _rulesService = rulesService;

  final ConfigRepository _configRepository;
  final CharacterRepository _characterRepository;
  final RulesService _rulesService;

  AppConfig? _config;
  CharacterSheet? _character;
  bool _isLoading = true;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  AppConfig? get config => _config;
  CharacterSheet? get character => _character;
  bool get hasCharacter => _character != null && _character!.name.trim().isNotEmpty;

  CharacterDerivedData? get derived {
    if (_config == null || _character == null) {
      return null;
    }
    return _rulesService.derive(_character!, _config!);
  }

  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _config = await _configRepository.load();
      _character = await _characterRepository.load();
    } catch (error) {
      _error = error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createCharacter(CharacterSheet character) async {
    final config = _config;
    if (config == null) {
      throw StateError('Configuration not loaded.');
    }

    final seededCharacter = character.copyWith(
      currentHp: _rulesService.derive(character, config).maxHp,
    );

    _character = seededCharacter;
    await _characterRepository.save(seededCharacter);
    notifyListeners();
  }

  Future<void> updateCharacter(CharacterSheet character) async {
    _character = character;
    await _characterRepository.save(character);
    notifyListeners();
  }

  Future<void> resetCharacter() async {
    _character = null;
    await _characterRepository.reset();
    notifyListeners();
  }
}
