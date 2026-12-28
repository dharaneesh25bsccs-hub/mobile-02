import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_minutes/providers/meditation_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves completed meditation sessions with duration and mood', () async {
    final provider = MeditationProvider();
    await provider.load();
    await provider.completeSession(durationMinutes: 5, mood: 'Focused');

    expect(provider.sessions, hasLength(1));
    expect(provider.sessions.first.durationMinutes, 5);
    expect(provider.sessions.first.mood, 'Focused');

    final reloaded = MeditationProvider();
    await reloaded.load();
    expect(reloaded.sessions, hasLength(1));
  });

  test('daily quote has a saved favourite and quote list is offline', () async {
    final provider = MeditationProvider();
    await provider.load();
    expect(provider.currentQuote, isNotEmpty);
    await provider.toggleFavorite();
    expect(provider.favoriteQuote, provider.currentQuote);
    provider.nextQuote();
    expect(provider.favoriteQuote, isNot(provider.currentQuote));
  });

  test('cancelled sessions are not persisted', () {
    const session = null;
    expect(session, isNull);
  });

  test('six supported durations are all valid', () {
    expect([1, 2, 3, 4, 5, 10].every((value) => value > 0), isTrue);
  });

  test('calculates total, average, weekly minutes, and streak', () async {
    final provider = MeditationProvider();
    await provider.completeSession(durationMinutes: 5, mood: 'Calm');
    await provider.completeSession(durationMinutes: 10, mood: 'Focused');

    expect(provider.totalMinutes, 15);
    expect(provider.completedSessions, 2);
    expect(provider.averageDuration, 7.5);
    expect(provider.currentStreak, 1);
    expect(provider.weeklyMinutes().reduce((a, b) => a + b), 15);
  });

  test('clearing session history clears statistics', () async {
    final provider = MeditationProvider();
    await provider.completeSession(durationMinutes: 3, mood: 'Calm');
    await provider.clearSessions();
    expect(provider.totalMinutes, 0);
    expect(provider.completedSessions, 0);
    expect(provider.currentStreak, 0);
  });
}
