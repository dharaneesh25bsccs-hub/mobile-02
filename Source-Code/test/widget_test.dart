import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_minutes/main.dart';
import 'package:mindful_minutes/screens/main_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindful_minutes/providers/auth_provider.dart';
import 'package:mindful_minutes/providers/theme_provider.dart';
import 'package:mindful_minutes/providers/meditation_provider.dart';
import 'package:mindful_minutes/providers/reminder_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app renders splash screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final authProvider = AuthProvider();
    await authProvider.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => MeditationProvider()),
          ChangeNotifierProvider(create: (_) => ReminderProvider()),
        ],
        child: const MindfulMinutesApp(),
      ),
    );

    expect(find.text('MindfulMinutes'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();
  });

  testWidgets('main shell exposes four navigation destinations', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => MeditationProvider()),
          ChangeNotifierProvider(create: (_) => ReminderProvider()),
        ],
        child: const MaterialApp(home: MainShell()),
      ),
    );

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('Reminders'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });
}
