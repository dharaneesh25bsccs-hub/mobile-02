import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/meditation_provider.dart';
import 'meditation_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedMood = 'Calm';
  int _selectedDuration = 1;

  final _moods = const [
    ('Calm', Icons.spa_rounded),
    ('Happy', Icons.sentiment_satisfied_rounded),
    ('Stressed', Icons.cloud_outlined),
    ('Focused', Icons.center_focus_strong_rounded),
    ('Tired', Icons.nights_stay_rounded),
  ];
  final _durations = const [1, 2, 3, 4, 5, 10];

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final meditation = context.watch<MeditationProvider>();
    final name = auth.currentUser?.name.split(' ').first;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('MindfulMinutes'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${_greeting()}${name == null || name.isEmpty ? '' : ', $name'}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(date),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meditation.currentQuote,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: meditation.nextQuote,
                          icon: const Icon(Icons.shuffle),
                          label: const Text('New Quote'),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Favourite Quote',
                          onPressed: meditation.toggleFavorite,
                          icon: Icon(
                            meditation.favoriteQuote == meditation.currentQuote
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('How are you feeling?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _moods.map((mood) {
                final selected = mood.$1 == _selectedMood;
                return ChoiceChip(
                  selected: selected,
                  avatar: Icon(mood.$2, size: 18),
                  label: Text(mood.$1),
                  onSelected: (_) => setState(() => _selectedMood = mood.$1),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Meditation duration',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _durations.map((duration) {
                final selected = duration == _selectedDuration;
                return ChoiceChip(
                  selected: selected,
                  label: Text('$duration min'),
                  onSelected: (_) =>
                      setState(() => _selectedDuration = duration),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MeditationPlayerScreen(
                      durationMinutes: _selectedDuration,
                      mood: _selectedMood,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Meditation'),
            ),
          ],
        ),
      ),
    );
  }
}
