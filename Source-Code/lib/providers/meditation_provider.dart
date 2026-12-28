import 'package:material_ui/material_ui.dart';

import '../models/meditation_session.dart';
import '../services/meditation_service.dart';

class MeditationProvider extends ChangeNotifier {
  MeditationProvider({MeditationService? service})
      : _service = service ?? MeditationService();

  final MeditationService _service;
  List<MeditationSession> _sessions = [];
  int _quoteIndex = 0;
  String? _favoriteQuote;

  List<MeditationSession> get sessions => List.unmodifiable(_sessions);
  String get currentQuote => _service.quotes[_quoteIndex];
  String? get favoriteQuote => _favoriteQuote;

  int get totalMinutes =>
      _sessions.fold(0, (sum, session) => sum + session.durationMinutes);
  int get completedSessions => _sessions.length;
  double get averageDuration =>
      _sessions.isEmpty ? 0 : totalMinutes / completedSessions;

  int get currentStreak {
    if (_sessions.isEmpty) return 0;
    final dates = _sessions.map((session) =>
        DateTime(session.completedAt.year, session.completedAt.month,
            session.completedAt.day)).toSet();
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!dates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<int> weeklyMinutes({DateTime? endingOn}) {
    final end = endingOn ?? DateTime.now();
    final endDate = DateTime(end.year, end.month, end.day);
    final totals = List<int>.filled(7, 0);
    for (final session in _sessions) {
      final date = DateTime(
        session.completedAt.year,
        session.completedAt.month,
        session.completedAt.day,
      );
      final difference = endDate.difference(date).inDays;
      if (difference >= 0 && difference < 7) {
        totals[6 - difference] += session.durationMinutes;
      }
    }
    return totals;
  }

  Future<void> load() async {
    _sessions = await _service.loadSessions();
    _quoteIndex = await _service.loadQuoteIndex();
    _favoriteQuote = await _service.loadFavoriteQuote();
    notifyListeners();
  }

  void nextQuote() {
    _quoteIndex = (_quoteIndex + 1) % _service.quotes.length;
    _service.saveQuoteIndex(_quoteIndex);
    notifyListeners();
  }

  Future<void> toggleFavorite() async {
    if (_favoriteQuote == currentQuote) {
      await _service.clearFavoriteQuote();
      _favoriteQuote = null;
    } else {
      await _service.saveFavoriteQuote(currentQuote);
      _favoriteQuote = currentQuote;
    }
    notifyListeners();
  }

  Future<void> completeSession({
    required int durationMinutes,
    required String mood,
  }) async {
    final session = MeditationSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      completedAt: DateTime.now(),
      durationMinutes: durationMinutes,
      mood: mood,
    );
    await _service.saveSession(session);
    _sessions = [..._sessions, session];
    notifyListeners();
  }

  Future<void> clearSessions() async {
    await _service.clearSessions();
    _sessions = [];
    notifyListeners();
  }
}
