import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/theme_controller.dart';
import '../models/task.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeController>().current;
    return Scaffold(
      body: Container(
        decoration: appTheme.backgroundDecoration,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _Header(),
                SizedBox(height: 20),
                _TimerCard(),
                SizedBox(height: 16),
                _ProgressCard(),
                SizedBox(height: 16),
                _ActionButtons(),
                SizedBox(height: 24),
                _RecentLogs(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Selector<ProfileProvider, String>(
              selector: (_, p) => p.profile.name,
              builder: (_, name, __) => Text(
                'Hi, $name 👋',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5),
              ),
            ),
            const SizedBox(height: 4),
            Selector<TimerProvider, bool>(
              selector: (_, p) => p.isRunning,
              builder: (_, running, __) => _StatusBadge(isRunning: running),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child:
              const Icon(Icons.person_outline, color: Colors.white, size: 22),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isRunning;
  const _StatusBadge({required this.isRunning});
  @override
  Widget build(BuildContext context) {
    final color = isRunning ? Colors.greenAccent : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3.5, backgroundColor: color),
          const SizedBox(width: 6),
          Text(
            isRunning ? 'Shift Active' : 'Offline',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard();
  @override
  Widget build(BuildContext context) {
    return Selector<TimerProvider, String>(
      selector: (_, p) => p.formattedTime,
      builder: (_, time, __) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Timer",
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 13)),
                const SizedBox(height: 4),
                Text(time,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 2,
                      fontFeatures: [FontFeature.tabularFigures()],
                    )),
              ],
            ),
            const Icon(Icons.timer_outlined, color: Colors.white54, size: 36),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();
  @override
  Widget build(BuildContext context) {
    return Selector2<TaskProvider, ProfileProvider,
        ({double total, double required})>(
      selector: (_, tp, pp) =>
          (total: tp.totalHours, required: pp.requiredHours),
      builder: (_, data, __) {
        final pct = (data.total / data.required).clamp(0.0, 1.0);
        final rem = (data.required - data.total).clamp(0.0, data.required);
        return Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              CircularPercentIndicator(
                radius: 90,
                lineWidth: 11,
                percent: pct,
                animation: true,
                animateFromLastPercent: true,
                circularStrokeCap: CircularStrokeCap.round,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(pct * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                          color: Colors.white),
                    ),
                    Text('Completed',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 12)),
                  ],
                ),
                progressColor: Colors.lightBlueAccent,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _tile('Done', '${data.total.toStringAsFixed(1)}h',
                      Icons.check_circle_outline),
                  _div(),
                  _tile('Remaining', '${rem.toStringAsFixed(1)}h',
                      Icons.timer_outlined),
                  _div(),
                  _tile('Required', '${data.required.toInt()}h',
                      Icons.flag_outlined),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(String label, String value, IconData icon) => Column(
        children: [
          Icon(icon, size: 15, color: Colors.white60),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55), fontSize: 11)),
        ],
      );

  Widget _div() => Container(
      width: 1, height: 36, color: Colors.white.withValues(alpha: 0.2));
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons();

  String _fmt(DateTime? dt) {
    if (dt == null) return '--:--';
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Selector<TimerProvider,
        ({bool running, DateTime? timeIn, DateTime? timeOut})>(
      selector: (_, p) => (
        running: p.isRunning,
        timeIn: p.sessionTimeIn,
        timeOut: p.sessionTimeOut,
      ),
      builder: (ctx, data, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timestamp row
          Row(
            children: [
              Expanded(
                child: _TimeStampBadge(
                  label: 'Time In',
                  time: _fmt(data.timeIn),
                  color: Colors.greenAccent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _TimeStampBadge(
                  label: 'Time Out',
                  time: _fmt(data.timeOut),
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _btn(
                  label: 'Time In',
                  icon: Icons.play_arrow_rounded,
                  color: Colors.white,
                  textColor: const Color(0xFF0D47A1),
                  onPressed: data.running
                      ? null
                      : () => ctx.read<TimerProvider>().start(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _btn(
                  label: 'Time Out',
                  icon: Icons.stop_rounded,
                  color: Colors.black.withValues(alpha: 0.25),
                  textColor: Colors.white,
                  onPressed: data.running
                      ? () async {
                          final hrs = await ctx.read<TimerProvider>().stop();
                          if (!ctx.mounted) return;
                          // Record even minutes-only sessions (> 0 seconds)
                          final elapsed = ctx.read<TimerProvider>().elapsed;
                          if (elapsed.inSeconds > 0) {
                            final today =
                                DateTime.now().toString().split(' ')[0];
                            final roundedHrs =
                                double.parse(hrs.toStringAsFixed(4));
                            await ctx.read<TaskProvider>().addTask(
                                  Task(
                                    title: 'Timer Session',
                                    description: 'Auto-logged from timer',
                                    dateStr: today,
                                    hours: roundedHrs,
                                  ),
                                );
                            if (!ctx.mounted) return;
                            final mins = elapsed.inMinutes;
                            final label = roundedHrs < 1.0
                                ? '$mins min(s) logged!'
                                : '${roundedHrs.toStringAsFixed(2)}h logged!';
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(label),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn({
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback? onPressed,
  }) =>
      ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          disabledBackgroundColor: color.withValues(alpha: 0.35),
          disabledForegroundColor: textColor.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(vertical: 18),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      );
}

class _TimeStampBadge extends StatelessWidget {
  final String label;
  final String time;
  final Color color;
  const _TimeStampBadge({
    required this.label,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
      ),
      child: Row(
        children: [
          Icon(
            label == 'Time In' ? Icons.login_rounded : Icons.logout_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: color.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
              Text(time,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentLogs extends StatelessWidget {
  const _RecentLogs();
  @override
  Widget build(BuildContext context) {
    return Selector<TaskProvider, List<Task>>(
      selector: (_, p) => p.tasks.take(3).toList(),
      builder: (_, recent, __) {
        if (recent.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Logs',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...recent.map((t) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined,
                          color: Colors.white70, size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                overflow: TextOverflow.ellipsis),
                            Text(t.dateStr,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          t.hours < 1.0
                              ? '+${(t.hours * 60).round()}m'
                              : '+${t.hours.toStringAsFixed(1)}h',
                          style: const TextStyle(
                              color: Color(0xFF1565C0),
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        );
      },
    );
  }
}
