import 'package:material_ui/material_ui.dart';

class SessionCompletionScreen extends StatelessWidget {
  const SessionCompletionScreen({
    super.key,
    required this.durationMinutes,
    required this.mood,
  });

  final int durationMinutes;
  final String mood;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, size: 96),
                const SizedBox(height: 20),
                Text(
                  'Session Complete',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text('You meditated for $durationMinutes minute${durationMinutes == 1 ? '' : 's'}'),
                const SizedBox(height: 8),
                Text('Mood: $mood'),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
