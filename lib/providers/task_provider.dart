import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  double _totalHours = 0;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  double get totalHours => _totalHours;

  Future<void> loadTasks() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    _tasks = await DatabaseHelper.instance.getAllTasks();
    _totalHours = await DatabaseHelper.instance.getTotalHours();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await DatabaseHelper.instance.insertTask(task);
    final saved = task.copyWith(id: id);
    _tasks.insert(0, saved);
    _totalHours += task.hours;
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await DatabaseHelper.instance.updateTask(task);
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _totalHours = (_totalHours - _tasks[i].hours + task.hours)
          .clamp(0, double.infinity);
      _tasks[i] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    final t = _tasks.firstWhere(
      (t) => t.id == id,
      orElse: () => Task(title: '', dateStr: '2000-01-01', hours: 0),
    );
    _totalHours = (_totalHours - t.hours).clamp(0, double.infinity);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Called on logout — clears in-memory state
  void clearTasks() {
    _tasks = [];
    _totalHours = 0;
    _isLoading = false;
    notifyListeners();
  }

  List<Task> getTasksForDay(int day, int month, int year) => _tasks
      .where((t) =>
          t.date.day == day && t.date.month == month && t.date.year == year)
      .toList();

  Map<int, double> getWeeklyHours({int? month, int? year}) {
    final now = DateTime.now();
    final m = month ?? now.month;
    final y = year ?? now.year;
    final Map<int, double> weekly = {1: 0, 2: 0, 3: 0, 4: 0};
    for (final t in _tasks) {
      if (t.date.month != m || t.date.year != y) continue;
      final w = ((t.date.day - 1) ~/ 7) + 1;
      if (w >= 1 && w <= 4) {
        weekly[w] = (weekly[w] ?? 0) + t.hours;
      }
    }
    return weekly;
  }

  Map<int, double> getMonthlyHeatmap({int? month, int? year}) {
    final now = DateTime.now();
    final m = month ?? now.month;
    final y = year ?? now.year;
    final Map<int, double> heat = {};
    for (final t in _tasks) {
      if (t.date.month != m || t.date.year != y) continue;
      heat[t.date.day] = (heat[t.date.day] ?? 0) + t.hours;
    }
    return heat;
  }

  /// Returns hours per day-of-week (1=Mon..5=Fri) for the current week
  Map<int, double> getCurrentWeekDailyHours() {
    final now = DateTime.now();
    // Find Monday of this week
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final Map<int, double> daily = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final t in _tasks) {
      final diff = t.date.difference(
          DateTime(monday.year, monday.month, monday.day)).inDays;
      if (diff >= 0 && diff <= 4) {
        final dow = diff + 1; // 1=Mon..5=Fri
        daily[dow] = (daily[dow] ?? 0) + t.hours;
      }
    }
    return daily;
  }
}
