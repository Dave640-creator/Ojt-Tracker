import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../providers/task_provider.dart';
import '../providers/profile_provider.dart';
import '../models/task.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Performance Analytics',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: context.watch<ThemeController>().current.backgroundDecoration,
        child: SafeArea(
          child: Consumer2<TaskProvider, ProfileProvider>(
            builder: (_, tp, pp, __) {
              final tasks = tp.tasks;
              final total = tp.totalHours;
              final required = pp.requiredHours;
              final weekly = tp.getWeeklyHours();
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.fromLTRB(24, 12, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _summaryRow(tasks, total),
                    const SizedBox(height: 28),
                    _sectionTitle(
                        'OJT Progress', Icons.show_chart_rounded),
                    const SizedBox(height: 14),
                    _ojtProgress(total, required),
                    const SizedBox(height: 28),
                    _sectionTitle(
                        'Weekly Breakdown', Icons.bar_chart_rounded),
                    const SizedBox(height: 14),
                    _weeklyBars(weekly),
                    const SizedBox(height: 28),
                    _sectionTitle(
                        'This Week (Mon–Fri)', Icons.today_rounded),
                    const SizedBox(height: 14),
                    _dailyProgress(tp.getCurrentWeekDailyHours()),
                    const SizedBox(height: 28),
                    _sectionTitle(
                        'Monthly Heatmap', Icons.grid_view_rounded),
                    const SizedBox(height: 14),
                    _heatmap(tp),
                    const SizedBox(height: 28),
                    _insightCard(total, tasks.length, required),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold)),
        ],
      );

  Widget _summaryRow(List<Task> tasks, double total) {
    final days = tasks.map((t) => t.dateStr).toSet().length;
    final avg = days > 0 ? total / days : 0.0;
    return Row(
      children: [
        _statCard('Total Hours', '${total.toStringAsFixed(1)}h',
            Icons.access_time_rounded),
        const SizedBox(width: 12),
        _statCard(
            'Days Logged', '$days', Icons.calendar_month_rounded),
        const SizedBox(width: 12),
        _statCard('Avg / Day', '${avg.toStringAsFixed(1)}h',
            Icons.trending_up_rounded),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.lightBlueAccent, size: 18),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 10)),
            ],
          ),
        ),
      );

  Widget _ojtProgress(double total, double required) {
    final pct = (total / required).clamp(0.0, 1.0);
    final rem = (required - total).clamp(0.0, required);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '${total.toStringAsFixed(1)} / ${required.toInt()} hrs',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              Text('${(pct * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                      color: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Stack(children: [
            Container(
              height: 14,
              width: double.infinity,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(7)),
            ),
            FractionallySizedBox(
              widthFactor: pct,
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [
                    Colors.lightBlueAccent,
                    Color(0xFF1565C0),
                  ]),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text('${rem.toStringAsFixed(1)} hours remaining',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13)),
        ],
      ),
    );
  }

  Widget _dailyProgress(Map<int, double> daily) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    const dayColors = [
      Color(0xFF64B5F6),
      Color(0xFF4FC3F7),
      Color(0xFF4DD0E1),
      Color(0xFF4DB6AC),
      Color(0xFF81C784),
    ];
    final maxH = daily.values.isEmpty
        ? 1.0
        : daily.values.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);
    final now = DateTime.now();
    final todayDow = now.weekday; // 1=Mon..7=Sun

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: List.generate(5, (i) {
          final dow = i + 1;
          final hrs = daily[dow] ?? 0;
          final pct = (hrs / maxH).clamp(0.0, 1.0);
          final isToday = dow == todayDow;
          final isPast = dow < todayDow;
          final color = dayColors[i];

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(days[i],
                          style: TextStyle(
                              color: isToday
                                  ? Colors.lightBlueAccent
                                  : Colors.white70,
                              fontSize: 12,
                              fontWeight: isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(children: [
                    Container(
                      height: 22,
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    FractionallySizedBox(
                      widthFactor: pct,
                      child: Container(
                        height: 22,
                        decoration: BoxDecoration(
                          color: hrs > 0
                              ? color.withValues(alpha: isPast ? 0.9 : 0.7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: isToday
                              ? Border.all(
                                  color: Colors.lightBlueAccent, width: 1)
                              : null,
                        ),
                      ),
                    ),
                    if (hrs > 0)
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '${hrs.toStringAsFixed(1)}h',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 14,
                  child: hrs > 0
                      ? Icon(Icons.check_circle,
                          color: color, size: 14)
                      : Icon(
                          isToday
                              ? Icons.radio_button_unchecked
                              : Icons.remove,
                          color: Colors.white30,
                          size: 14),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _weeklyBars(Map<int, double> weekly) {
    final maxH = weekly.values.isEmpty
        ? 1.0
        : weekly.values
            .reduce((a, b) => a > b ? a : b)
            .clamp(1.0, double.infinity);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: List.generate(4, (i) {
          final w = i + 1;
          final hrs = weekly[w] ?? 0;
          final pct = hrs / maxH;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text('Week $w',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                ),
                Expanded(
                  child: Stack(children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    FractionallySizedBox(
                      widthFactor: pct.clamp(0.0, 1.0),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            Colors.lightBlueAccent,
                            Color(0xFF1565C0),
                          ]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 44,
                  child: Text('${hrs.toStringAsFixed(1)}h',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _heatmap(TaskProvider tp) {
    final now = DateTime.now();
    final heat = tp.getMonthlyHeatmap(
        month: now.month, year: now.year);
    final daysInMonth =
        DateTime(now.year, now.month + 1, 0).day;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
              childAspectRatio: 1,
            ),
            itemBuilder: (_, i) {
              final day = i + 1;
              final hrs = heat[day] ?? 0.0;
              final isToday = day == now.day;
              Color cellColor;
              if (hrs == 0) {
                cellColor = Colors.white.withValues(alpha: 0.07);
              } else if (hrs < 4) {
                cellColor =
                    Colors.lightBlueAccent.withValues(alpha: 0.4);
              } else if (hrs < 8) {
                cellColor =
                    Colors.lightBlueAccent.withValues(alpha: 0.7);
              } else {
                cellColor = Colors.lightBlueAccent;
              }
              return Tooltip(
                message: hrs > 0
                    ? '${hrs.toStringAsFixed(1)}h'
                    : 'No log',
                child: Container(
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(4),
                    border: isToday
                        ? Border.all(
                            color: Colors.white, width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Text('$day',
                        style: TextStyle(
                            fontSize: 9,
                            color: hrs > 0
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _heatLeg(Colors.white.withValues(alpha: 0.07), 'None'),
              const SizedBox(width: 8),
              _heatLeg(
                  Colors.lightBlueAccent.withValues(alpha: 0.4), '<4h'),
              const SizedBox(width: 8),
              _heatLeg(
                  Colors.lightBlueAccent.withValues(alpha: 0.7), '<8h'),
              const SizedBox(width: 8),
              _heatLeg(Colors.lightBlueAccent, '8h+'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heatLeg(Color c, String label) => Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 10)),
        ],
      );

  Widget _insightCard(
      double total, int count, double required) {
    final pct = total / required * 100;
    String msg;
    if (total == 0) {
      msg = 'Start logging your OJT hours to track progress!';
    } else if (pct < 25) {
      msg =
          "You're at ${pct.toStringAsFixed(1)}% — keep logging daily!";
    } else if (pct < 50) {
      msg =
          "Quarter done! ${pct.toStringAsFixed(1)}% with $count tasks logged.";
    } else if (pct < 75) {
      msg =
          "Over halfway! ${pct.toStringAsFixed(1)}% complete. Great job!";
    } else {
      msg =
          "Almost there! ${pct.toStringAsFixed(1)}% — finish strong!";
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.lightBlueAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.lightBlueAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.insights_rounded,
              color: Colors.lightBlueAccent, size: 24),
          const SizedBox(width: 14),
          Expanded(
              child: Text(msg,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5))),
        ],
      ),
    );
  }
}
