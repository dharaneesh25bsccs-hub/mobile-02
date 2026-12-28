import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meditation_session.dart';

class MeditationService {
  static const _sessionsKey = 'completed_meditation_sessions';
  static const _favoriteKey = 'favorite_mindfulness_quote';
  static const _quoteIndexKey = 'mindfulness_quote_index';

  final List<String> quotes = const [
    'Breathe in peace, breathe out stress.',
    'Be present, be peaceful, be mindful.',
    'Every moment is a fresh beginning.',
    'Slow down and enjoy the little things.',
    'Find peace within yourself.',
    'A calm mind brings a peaceful life.',
    'Take a moment, breathe, and begin again.',
    'Your peace matters.',
    'Small moments of calm create beautiful days.',
    'Focus on the present, not the worries.',
  ];

  Future<List<MeditationSession>> loadSessions() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_sessionsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) =>
            MeditationSession.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSession(MeditationSession session) async {
    final sessions = await loadSessions();
    sessions.add(session);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _sessionsKey,
      jsonEncode(sessions.map((item) => item.toJson()).toList()),
    );
  }

  Future<int> loadQuoteIndex() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getInt(_quoteIndexKey);
    if (stored != null) return stored;
    final day = DateTime.now().toUtc();
    final epoch = DateTime.utc(1970, 1, 1);
    return day.difference(epoch).inDays % quotes.length;
  }

  Future<void> saveQuoteIndex(int index) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_quoteIndexKey, index);
  }

  Future<String?> loadFavoriteQuote() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_favoriteKey);
  }

  Future<void> saveFavoriteQuote(String quote) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_favoriteKey, quote);
  }

  Future<void> clearFavoriteQuote() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_favoriteKey);
  }

  Future<void> clearSessions() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionsKey);
  }
}
