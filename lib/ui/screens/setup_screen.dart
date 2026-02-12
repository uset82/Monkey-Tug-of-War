import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/question.dart';
import '../../domain/models/level_config.dart';
import '../../app/theme.dart';
import '../../state/providers.dart';

class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Math Tug of War',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    _buildTeamInputs(context, settings, settingsNotifier),
                    const SizedBox(height: 32),
                    _buildGameSettings(context, settings, settingsNotifier),
                    const SizedBox(height: 48),
                    _buildStartButton(context, ref),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTeamInputs(BuildContext context, SettingsState settings, SettingsNotifier notifier) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Team Names', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: TextEditingController(text: settings.teamAName)
                      ..selection = TextSelection.collapsed(offset: settings.teamAName.length),
                    onChanged: notifier.setTeamAName,
                    decoration: InputDecoration(
                      labelText: 'Team A',
                      prefixIcon: Icon(Icons.group, color: AppTheme.teamAColor),
                    ),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: TextField(
                    controller: TextEditingController(text: settings.teamBName)
                      ..selection = TextSelection.collapsed(offset: settings.teamBName.length),
                    onChanged: notifier.setTeamBName,
                    decoration: InputDecoration(
                      labelText: 'Team B',
                      prefixIcon: Icon(Icons.group, color: AppTheme.teamBColor),
                    ),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameSettings(BuildContext context, SettingsState settings, SettingsNotifier notifier) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Game Settings', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Operation>(
                    initialValue: settings.mode,
                    onChanged: (v) => v != null ? notifier.setMode(v) : null,
                    items: Operation.values.map((op) => DropdownMenuItem(value: op, child: Text(op.name))).toList(),
                    decoration: const InputDecoration(labelText: 'Mode'),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: settings.level,
                    onChanged: (v) => v != null ? notifier.setLevel(v) : null,
                    items: LevelConfig.availableLevels.map((l) => DropdownMenuItem(value: l, child: Text('Level '))).toList(),
                    decoration: const InputDecoration(labelText: 'Level'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Time: s', style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: settings.timePerQuestionSec.toDouble(),
              min: 5,
              max: 30,
              divisions: 25,
              onChanged: (v) => notifier.setTimePerQuestion(v.round()),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Simultaneous Mode'),
              subtitle: Text(settings.simultaneous ? 'Both teams answer together' : 'Teams take turns'),
              value: settings.simultaneous,
              onChanged: notifier.setSimultaneous,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartButton(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () {
        ref.read(gameProvider.notifier).startGame();
        context.go('/game');
      },
      icon: const Icon(Icons.play_arrow, size: 32),
      label: const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('START GAME', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
