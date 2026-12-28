import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../services/notification_service.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Future<void> _showReminderDialog(
    BuildContext context, {
    Reminder? reminder,
  }) async {
    final labelController =
        TextEditingController(text: reminder?.label ?? '');
    var time = TimeOfDay(
      hour: reminder?.hour ?? 8,
      minute: reminder?.minute ?? 0,
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(reminder == null ? 'Add reminder' : 'Edit reminder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(
                  labelText: 'Custom label',
                  hintText: 'Morning mindfulness',
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (selected != null) {
                    setState(() => time = selected);
                  }
                },
                icon: const Icon(Icons.schedule),
                label: Text(time.format(context)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final label = labelController.text.trim();
    labelController.dispose();
    if (saved != true || label.isEmpty || !context.mounted) return;

    final provider = context.read<ReminderProvider>();
    if (reminder == null) {
      await provider.add(
        label: label,
        hour: time.hour,
        minute: time.minute,
      );
      final added = provider.reminders.last;
      await NotificationService.scheduleDaily(added);
    } else {
      await provider.edit(
        reminder,
        label: label,
        hour: time.hour,
        minute: time.minute,
      );
      final updated = reminder.copyWith(
        label: label,
        hour: time.hour,
        minute: time.minute,
      );
      if (updated.enabled) {
        await NotificationService.scheduleDaily(updated);
      } else {
        await NotificationService.cancel(updated.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final reminders = [...provider.reminders]
      ..sort((a, b) =>
          (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderDialog(context),
        child: const Icon(Icons.add),
      ),
      body: reminders.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 56),
                  SizedBox(height: 12),
                  Text('No reminders yet'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final reminder = reminders[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(reminder.label),
                    subtitle: Text(reminder.timeLabel),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: () => _showReminderDialog(
                            context,
                            reminder: reminder,
                          ),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        Switch(
                          value: reminder.enabled,
                          onChanged: (_) async {
                            await provider.toggle(reminder);
                            if (reminder.enabled) {
                              await NotificationService.cancel(reminder.id);
                            } else {
                              await NotificationService.scheduleDaily(reminder);
                            }
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () async {
                            await NotificationService.cancel(reminder.id);
                            await provider.delete(reminder);
                          },
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
