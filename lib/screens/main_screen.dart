import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../providers/timer_provider.dart';
import '../providers/task_provider.dart';
import '../providers/profile_provider.dart';
import '../models/task.dart';
import 'dashboard_page.dart';
import 'logs_page.dart';
import 'calendar_page.dart';
import 'reports_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    LogsPage(),
    CalendarPage(),
    ReportsPage(),
    ProfilePage(),
    SettingsPage(),
  ];

  static const _navItems = [
    (Icons.dashboard_rounded, 'Home'),
    (Icons.list_alt_rounded, 'Logs'),
    (Icons.calendar_month_rounded, 'Dates'),
    (Icons.bar_chart_rounded, 'Stats'),
    (Icons.person_rounded, 'Profile'),
    (Icons.settings_rounded, 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<ProfileProvider>().loadProfile('');
      await context.read<TaskProvider>().loadTasks();
      await context.read<TimerProvider>().init();
      if (!mounted) return;
      // Show forgot time-out dialog if needed
      if (context.read<TimerProvider>().forgotTimeOut) {
        _showForgotTimeOutDialog();
      }
    });
  }

  void _showForgotTimeOutDialog() {
    final timer = context.read<TimerProvider>();
    final timeIn = timer.forgottenTimeIn!;
    TimeOfDay selectedTime = const TimeOfDay(hour: 17, minute: 0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: const [
              Icon(Icons.access_time_filled,
                  color: Colors.orangeAccent, size: 24),
              SizedBox(width: 10),
              Text('Forgot to Time Out',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You timed in on:',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatDate(timeIn)}  •  ${_formatTime(TimeOfDay.fromDateTime(timeIn))}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 20),
              Text(
                'What time did you time out?',
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: ctx,
                    initialTime: selectedTime,
                  );
                  if (picked != null) {
                    setDlgState(() => selectedTime = picked);
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFF1565C0).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule,
                          color: Color(0xFF1565C0), size: 20),
                      const SizedBox(width: 12),
                      Text(
                        _formatTime(selectedTime),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0),
                            letterSpacing: 1),
                      ),
                      const Spacer(),
                      const Icon(Icons.edit,
                          color: Color(0xFF1565C0), size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to change the time',
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await context.read<TimerProvider>().dismissForgottenTimeOut();
              },
              child: const Text('I never timed in',
                  style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final timeOut = DateTime(
                  timeIn.year,
                  timeIn.month,
                  timeIn.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                final hrs = await context
                    .read<TimerProvider>()
                    .resolveForgottenTimeOut(timeOut);
                if (!mounted) return;
                if (hrs > 0) {
                  await context.read<TaskProvider>().addTask(Task(
                        title: 'Timer Session',
                        description: 'Auto-logged (forgot to time out)',
                        dateStr: _formatDate(timeIn),
                        hours: double.parse(hrs.toStringAsFixed(2)),
                      ));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${hrs.toStringAsFixed(2)}h logged for ${_formatDate(timeIn)}!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _formatTime(TimeOfDay t) =>
      '${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}';

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeController>().current;

    return Scaffold(
      extendBody: true,
      backgroundColor: appTheme.gradientEnd,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        height: 72,
        decoration: BoxDecoration(
          color: appTheme.gradientEnd.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            _navItems.length,
            (i) => _NavItem(
              icon: _navItems[i].$1,
              label: _navItems[i].$2,
              selected: _index == i,
              onTap: () => setState(() => _index = i),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: selected ? Colors.lightBlueAccent : Colors.white54,
                size: selected ? 24 : 22),
            if (selected) ...[
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold)),
            ],
          ],
        ),
      ),
    );
  }
}
