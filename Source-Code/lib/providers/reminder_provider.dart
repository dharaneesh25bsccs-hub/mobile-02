import 'package:flutter/foundation.dart';

import '../models/reminder.dart';
import '../services/reminder_service.dart';

class ReminderProvider extends ChangeNotifier {
  ReminderProvider({ReminderService? service})
      : _service = service ?? ReminderService();

  final ReminderService _service;
  List<Reminder> _reminders = [];

  List<Reminder> get reminders => List.unmodifiable(_reminders);

  Future<void> load() async {
    _reminders = await _service.load();
    notifyListeners();
  }

  Future<void> add({
    required String label,
    required int hour,
    required int minute,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch;
    _reminders = [
      ..._reminders,
      Reminder(
        id: id,
        label: label.trim(),
        hour: hour,
        minute: minute,
        enabled: true,
      ),
    ];
    await _service.save(_reminders);
    notifyListeners();
  }

  Future<void> edit(
    Reminder reminder, {
    required String label,
    required int hour,
    required int minute,
  }) async {
    _reminders = _reminders
        .map((item) => item.id == reminder.id
            ? item.copyWith(label: label.trim(), hour: hour, minute: minute)
            : item)
        .toList();
    await _service.save(_reminders);
    notifyListeners();
  }

  Future<void> toggle(Reminder reminder) async {
    _reminders = _reminders
        .map((item) => item.id == reminder.id
            ? item.copyWith(enabled: !item.enabled)
            : item)
        .toList();
    await _service.save(_reminders);
    notifyListeners();
  }

  Future<void> delete(Reminder reminder) async {
    _reminders =
        _reminders.where((item) => item.id != reminder.id).toList();
    await _service.save(_reminders);
    notifyListeners();
  }

  Future<void> clear() async {
    await _service.clear();
    _reminders = [];
    notifyListeners();
  }
}
