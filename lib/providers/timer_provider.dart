import 'dart:async';
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/activity_log.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;
  DateTime? _startTime;
  ActivityLog? _activeLog;

  // Set to true if a forgotten time-out was detected on init
  bool _forgotTimeOut = false;
  DateTime? _forgottenTimeIn;

  bool get isRunning => _isRunning;
  Duration get elapsed => _elapsed;
  bool get forgotTimeOut => _forgotTimeOut;
  DateTime? get forgottenTimeIn => _forgottenTimeIn;
  DateTime? get sessionTimeIn => _activeLog?.timeIn;
  DateTime? get sessionTimeOut => _activeLog?.timeOut;

  String get formattedTime {
    final h = _elapsed.inHours.toString().padLeft(2, '0');
    final m = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final s = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  double get elapsedHours => _elapsed.inSeconds / 3600;

  /// Call once after login — resumes any active timer session.
  /// If the active session started on a PREVIOUS day, flags forgotTimeOut.
  Future<void> init() async {
    final active = await DatabaseHelper.instance.getActiveLog();
    if (active != null) {
      final now = DateTime.now();
      final startedToday = active.timeIn.year == now.year &&
          active.timeIn.month == now.month &&
          active.timeIn.day == now.day;

      if (!startedToday) {
        // Forgot to time out — flag it, pause the timer
        _forgotTimeOut = true;
        _forgottenTimeIn = active.timeIn;
        _activeLog = active;
        _isRunning = false;
        notifyListeners();
      } else {
        // Normal resume
        _activeLog = active;
        _startTime = active.timeIn;
        _elapsed = now.difference(active.timeIn);
        _isRunning = true;
        _startTicker();
        notifyListeners();
      }
    }
  }

  /// Called when user picks their missed time-out time.
  /// Saves the session and creates a task log entry.
  Future<double> resolveForgottenTimeOut(DateTime timeOut) async {
    if (_activeLog == null) return 0;

    final timeIn = _activeLog!.timeIn;
    // Clamp timeOut to end of that day (23:59) if they picked too late
    final endOfDay = DateTime(timeIn.year, timeIn.month, timeIn.day, 23, 59);
    final actualTimeOut = timeOut.isAfter(endOfDay) ? endOfDay : timeOut;

    final hrs = actualTimeOut.difference(timeIn).inSeconds / 3600;
    final completed = _activeLog!.copyWith(
      timeOut: actualTimeOut,
      hoursRendered: hrs,
    );
    await DatabaseHelper.instance.updateActivityLog(completed);

    _activeLog = null;
    _forgotTimeOut = false;
    _forgottenTimeIn = null;
    _elapsed = Duration.zero;
    _isRunning = false;
    notifyListeners();
    return hrs;
  }

  /// Dismiss without saving (user says they never actually timed in)
  Future<void> dismissForgottenTimeOut() async {
    if (_activeLog?.id != null) {
      await DatabaseHelper.instance.deleteActivityLog(_activeLog!.id!);
    }
    _activeLog = null;
    _forgotTimeOut = false;
    _forgottenTimeIn = null;
    notifyListeners();
  }

  Future<void> start() async {
    if (_isRunning) return;
    final now = DateTime.now();
    _startTime = now;
    _elapsed = Duration.zero;
    _isRunning = true;
    _activeLog = null; // clear previous session display

    final log = ActivityLog(timeIn: now);
    final id = await DatabaseHelper.instance.insertActivityLog(log);
    _activeLog = log.copyWith(id: id);

    _startTicker();
    notifyListeners();
  }

  Future<double> stop() async {
    if (!_isRunning || _activeLog == null) return 0;
    _ticker?.cancel();
    _ticker = null;
    _isRunning = false;

    final now = DateTime.now();
    final hrs = _elapsed.inSeconds / 3600;
    final completed = _activeLog!.copyWith(
      timeOut: now,
      hoursRendered: hrs,
    );
    await DatabaseHelper.instance.updateActivityLog(completed);
    _activeLog = completed; // keep for display
    notifyListeners();
    return hrs;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed = DateTime.now().difference(_startTime!);
      notifyListeners();
    });
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _elapsed = Duration.zero;
    _isRunning = false;
    _startTime = null;
    _activeLog = null;
    _forgotTimeOut = false;
    _forgottenTimeIn = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
