import 'package:flutter/material.dart';

import 'repositories/character_repository.dart';
import 'repositories/config_repository.dart';
import 'screens/character_home_screen.dart';
import 'screens/create_character_screen.dart';
import 'services/app_controller.dart';
import 'services/rules_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CharacterSheetApp());
}

class CharacterSheetApp extends StatefulWidget {
  const CharacterSheetApp({super.key});

  @override
  State<CharacterSheetApp> createState() => _CharacterSheetAppState();
}

class _CharacterSheetAppState extends State<CharacterSheetApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      configRepository: ConfigRepository(),
      characterRepository: CharacterRepository(),
      rulesService: const RulesService(),
    );
    _controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Scheda D&D 3.5',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF234E52),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (_controller.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_controller.error != null) {
      return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_controller.error!))));
    }

    final config = _controller.config!;
    final character = _controller.character;
    final derived = _controller.derived;

    if (character == null || !_controller.hasCharacter || derived == null) {
      return CreateCharacterScreen(
        config: config,
        onSave: (character) async => _controller.createCharacter(character),
      );
    }

    return CharacterHomeScreen(
      character: character,
      derived: derived,
      onChanged: (character) async => _controller.updateCharacter(character),
      onReset: () async => _controller.resetCharacter(),
    );
  }
}
