import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/meditation_provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _weekdayLabel(int index) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final date = now.subtract(Duration(days: 6 - index));
    return labels[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final meditation = context.watch<MeditationProvider>();
    final totals = meditation.weeklyMinutes();
    final history = [...meditation.sessions]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _StatCard(
                icon: Icons.timer_outlined,
                label: 'Total minutes',
                value: '${meditation.totalMinutes}',
              ),
              _StatCard(
                icon: Icons.check_circle_outline,
                label: 'Sessions',
                value: '${meditation.completedSessions}',
              ),
              _StatCard(
                icon: Icons.local_fire_department_outlined,
                label: 'Current streak',
                value: '${meditation.currentStreak}',
              ),
              _StatCard(
                icon: Icons.insights_outlined,
                label: 'Average',
                value: '${meditation.averageDuration.toStringAsFixed(1)} min',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: Text(
                      'Last 7 days',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        maxY: totals.isEmpty
                            ? 10
                            : (totals.reduce((a, b) => a > b ? a : b)
                                    .toDouble() +
                                2),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) =>
                                  Text(_weekdayLabel(value.toInt())),
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        barGroups: List.generate(
                          7,
                          (index) => BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: totals[index].toDouble(),
                                width: 18,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Session History',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No completed sessions yet.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...history.map(
              (session) => Card(
                child: ListTile(
                  leading: const Icon(Icons.self_improvement_rounded),
                  title: Text('${session.durationMinutes} minutes - ${session.mood}'),
                  subtitle: Text(
                    MaterialLocalizations.of(context).formatFullDate(
                      session.completedAt,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
