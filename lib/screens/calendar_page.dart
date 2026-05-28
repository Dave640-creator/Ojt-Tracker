import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  int? _selectedDay;

  static const _months = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;

  void _prev() => setState(() {
        _month == 1 ? (_month = 12, _year--) : _month--;
        _selectedDay = null;
      });

  void _next() => setState(() {
        _month == 12 ? (_month = 1, _year++) : _month++;
        _selectedDay = null;
      });

  void _onDayTap(BuildContext context, int day) {
    setState(() => _selectedDay = day);
    final tasks =
        context.read<TaskProvider>().getTasksForDay(day, _month, _year);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DaySheet(
        day: day,
        month: _month,
        year: _year,
        monthName: _months[_month],
        tasks: tasks,
        onAdd: () {
          Navigator.pop(context);
          _showAddTask(context, day);
        },
      ),
    );
  }

  void _showAddTask(BuildContext context, int day) {
    final taskCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final now = DateTime.now();
    final dateStr =
        '$_year-${_month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

    // Auto-generate time label for display
    final isToday = day == now.day && _month == now.month && _year == now.year;
    final timeLabel = isToday
        ? '${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'AM' : 'PM'}'
        : '--:--';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Log for ${_months[_month]} $day',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Auto-time badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: Color(0xFF1565C0), size: 18),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Log Time (Auto)',
                          style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF1565C0),
                              fontWeight: FontWeight.w600)),
                      Text(timeLabel,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D47A1))),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.lock_outline,
                      color: Color(0xFF1565C0), size: 14),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _inp(taskCtrl, 'Task / Activity', Icons.edit_outlined),
            const SizedBox(height: 12),
            _inp(descCtrl, 'Description (optional)', Icons.notes_outlined),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              if (taskCtrl.text.trim().isEmpty) return;
              // hours = 0; actual hours are tracked by timer not manual entry
              context.read<TaskProvider>().addTask(Task(
                    title: taskCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    dateStr: dateStr,
                    hours: 0,
                  ));
              Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static Widget _inp(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Attendance Grid',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration:
            context.watch<ThemeController>().current.backgroundDecoration,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              children: [
                _buildMonthNav(),
                const SizedBox(height: 10),
                _buildDayLabels(),
                const SizedBox(height: 8),
                Expanded(
                  child: Consumer<TaskProvider>(
                    builder: (ctx, provider, _) => GridView.builder(
                      itemCount: _daysInMonth,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemBuilder: (ctx, i) {
                        final day = i + 1;
                        final logged = provider
                            .getTasksForDay(day, _month, _year)
                            .isNotEmpty;
                        final isToday = day == DateTime.now().day &&
                            _month == DateTime.now().month &&
                            _year == DateTime.now().year;
                        return _DayCell(
                          day: day,
                          isLogged: logged,
                          isToday: isToday,
                          isSelected: _selectedDay == day,
                          onTap: () => _onDayTap(ctx, day),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildLegend(),
                const SizedBox(height: 90),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthNav() {
    return Row(
      children: [
        IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: _prev),
        Expanded(
          child: Consumer<TaskProvider>(
            builder: (_, p, __) {
              final count = p.tasks
                  .where((t) => t.date.month == _month && t.date.year == _year)
                  .map((t) => t.dateStr)
                  .toSet()
                  .length;
              return Column(
                children: [
                  Text('${_months[_month]} $_year',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  Text('$count day${count != 1 ? 's' : ''} logged',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 12)),
                ],
              );
            },
          ),
        ),
        IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: _next),
      ],
    );
  }

  Widget _buildDayLabels() {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(l,
                      style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(Colors.white.withValues(alpha: 0.12), 'No log'),
        const SizedBox(width: 16),
        _dot(Colors.white, 'Logged'),
        const SizedBox(width: 16),
        _dot(Colors.lightBlueAccent, 'Today'),
      ],
    );
  }

  Widget _dot(Color c, String label) => Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: c, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      );
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isLogged;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;
  const _DayCell({
    required this.day,
    required this.isLogged,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    Color borderColor;

    if (isSelected) {
      bg = Colors.lightBlueAccent.withValues(alpha: 0.45);
      textColor = Colors.white;
      borderColor = Colors.lightBlueAccent;
    } else if (isLogged) {
      bg = Colors.white;
      textColor = const Color(0xFF0D47A1);
      borderColor = Colors.white;
    } else if (isToday) {
      bg = Colors.lightBlueAccent.withValues(alpha: 0.2);
      textColor = Colors.white;
      borderColor = Colors.lightBlueAccent;
    } else {
      bg = Colors.white.withValues(alpha: 0.1);
      textColor = Colors.white70;
      borderColor = Colors.white.withValues(alpha: 0.2);
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$day',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: textColor)),
              if (isLogged)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                      color:
                          isSelected ? Colors.white : const Color(0xFF1565C0),
                      shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaySheet extends StatelessWidget {
  final int day, month, year;
  final String monthName;
  final List<Task> tasks;
  final VoidCallback onAdd;
  const _DaySheet({
    required this.day,
    required this.month,
    required this.year,
    required this.monthName,
    required this.tasks,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final total = tasks.fold<double>(0, (s, t) => s + t.hours);
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D47A1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$monthName $day, $year',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                      Text(
                          tasks.isEmpty
                              ? 'No logs yet'
                              : '${tasks.length} log${tasks.length > 1 ? 's' : ''} · ${total.toStringAsFixed(1)}h',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: onAdd,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent,
                      foregroundColor: const Color(0xFF0D47A1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_note,
                              size: 48,
                              color: Colors.white.withValues(alpha: 0.3)),
                          const SizedBox(height: 8),
                          Text('No entries for this day',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5))),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: ctrl,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: tasks.length,
                      itemBuilder: (_, i) {
                        final t = tasks[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: Colors.lightBlueAccent, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.title,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600)),
                                    if (t.description.isNotEmpty)
                                      Text(t.description,
                                          style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.5),
                                              fontSize: 12)),
                                  ],
                                ),
                              ),
                              Text('${t.hours.toStringAsFixed(1)}h',
                                  style: const TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
