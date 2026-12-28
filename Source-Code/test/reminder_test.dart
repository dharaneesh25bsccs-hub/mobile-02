import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_minutes/providers/reminder_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('adds, edits, toggles, and persists reminders', () async {
    final provider = ReminderProvider();
    await provider.load();
    await provider.add(label: 'Morning calm', hour: 8, minute: 30);
    expect(provider.reminders, hasLength(1));

    final reminder = provider.reminders.first;
    await provider.edit(
      reminder,
      label: 'Evening calm',
      hour: 20,
      minute: 15,
    );
    expect(provider.reminders.first.label, 'Evening calm');
    expect(provider.reminders.first.timeLabel, '08:15 PM');

    await provider.toggle(provider.reminders.first);
    expect(provider.reminders.first.enabled, isFalse);

    final reloaded = ReminderProvider();
    await reloaded.load();
    expect(reloaded.reminders, hasLength(1));
    expect(reloaded.reminders.first.enabled, isFalse);
  });

  test('deletes and clears reminders', () async {
    final provider = ReminderProvider();
    await provider.add(label: 'Meditate', hour: 7, minute: 0);
    await provider.delete(provider.reminders.first);
    expect(provider.reminders, isEmpty);

    await provider.add(label: 'Meditate later', hour: 18, minute: 0);
    await provider.clear();
    expect(provider.reminders, isEmpty);
  });
}
