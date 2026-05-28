import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../providers/theme_controller.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../models/activity_log.dart';
import '../database/database_helper.dart';
import '../utils/validators.dart';

class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  List<ActivityLog> _activityLogs = [];
  bool _loadingLogs = true;

  // ── Live clock: rebuilds every second so active sessions show elapsed time ──
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _fetchActivityLogs();

    // Poll DB every 2 s so a time-in/out from another page appears instantly
    _ticker = Timer.periodic(const Duration(seconds: 2), (_) {
      _fetchActivityLogs(silent: true);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// [silent] = true → don't show the loading spinner on re-fetch
  Future<void> _fetchActivityLogs({bool silent = false}) async {
    final logs = await DatabaseHelper.instance.getAllActivityLogs();
    if (!mounted) return;
    setState(() {
      _activityLogs = logs;
      if (!silent) _loadingLogs = false;
    });
  }

  // ── Manually call this after a time-in or time-out action ──
  void refreshLogs() => _fetchActivityLogs(silent: true);

  String _fmtTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String _fmtDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Future<String?> _saveAttachment(String sourcePath) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final ext = p.extension(sourcePath);
      final name = 'attach_${DateTime.now().millisecondsSinceEpoch}$ext';
      final dest = File(p.join(dir.path, name));
      await File(sourcePath).copy(dest.path);
      return dest.path;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return null;
    return _saveAttachment(picked.path);
  }

  Future<String?> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty) return null;
    final path = result.files.single.path;
    if (path == null) return null;
    return _saveAttachment(path);
  }

  Future<String?> _showAttachmentPicker(BuildContext rootCtx) async {
    final completer = Completer<String?>();
    await showModalBottomSheet<void>(
      context: rootCtx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D47A1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text('Add Attachment',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _attachBtn(
                    icon: Icons.camera_alt_outlined,
                    label: 'Camera',
                    onTap: () async {
                      Navigator.pop(rootCtx);
                      final path = await _pickImage(ImageSource.camera);
                      if (!completer.isCompleted) completer.complete(path);
                    }),
                _attachBtn(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    onTap: () async {
                      Navigator.pop(rootCtx);
                      final path = await _pickImage(ImageSource.gallery);
                      if (!completer.isCompleted) completer.complete(path);
                    }),
                _attachBtn(
                    icon: Icons.attach_file_rounded,
                    label: 'File',
                    onTap: () async {
                      Navigator.pop(rootCtx);
                      final path = await _pickFile();
                      if (!completer.isCompleted) completer.complete(path);
                    }),
              ],
            ),
          ],
        ),
      ),
    );
    if (!completer.isCompleted) completer.complete(null);
    return completer.future;
  }

  Widget _attachBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Icon(icon, color: Colors.lightBlueAccent, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      );

  void _showForm(BuildContext context, {Task? existing}) {
    final taskCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final hoursCtrl = TextEditingController(
        text: existing != null ? existing.hours.toString() : '');
    final dateCtrl = TextEditingController(
        text: existing?.dateStr ?? DateTime.now().toString().split(' ')[0]);
    String? dateError;
    String? hoursError;
    String? attachmentPath = existing?.attachmentPath;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            existing == null ? 'New Log Entry' : 'Edit Log',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(taskCtrl, 'Task Name', Icons.assignment_outlined),
                const SizedBox(height: 12),
                _field(
                    descCtrl, 'Description (optional)', Icons.notes_outlined),
                const SizedBox(height: 12),
                _field(hoursCtrl, 'Hours Spent', Icons.timer_outlined,
                    isNumber: true, error: hoursError),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _field(dateCtrl, 'Date (YYYY-MM-DD)',
                          Icons.calendar_today_outlined,
                          error: dateError),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF1565C0).withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.date_range,
                          color: Color(0xFF1565C0)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          dateCtrl.text = picked.toString().split(' ')[0];
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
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
                final dErr = Validators.validateDate(dateCtrl.text);
                final hErr = Validators.validateHours(hoursCtrl.text);
                if (dErr != null || hErr != null) {
                  setDlgState(() {
                    dateError = dErr;
                    hoursError = hErr;
                  });
                  return;
                }
                if (taskCtrl.text.trim().isEmpty) return;
                final dateStr = dateCtrl.text.trim().isEmpty
                    ? DateTime.now().toString().split(' ')[0]
                    : dateCtrl.text.trim();
                final hrs = double.tryParse(hoursCtrl.text.trim()) ?? 0;
                if (existing == null) {
                  context.read<TaskProvider>().addTask(Task(
                        title: taskCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        dateStr: dateStr,
                        hours: hrs,
                        attachmentPath: attachmentPath,
                      ));
                } else {
                  context.read<TaskProvider>().updateTask(existing.copyWith(
                        title: taskCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        dateStr: dateStr,
                        hours: hrs,
                        attachmentPath: attachmentPath,
                        clearAttachment: attachmentPath == null,
                      ));
                }
                Navigator.pop(ctx);
              },
              child: Text(
                existing == null ? 'Save' : 'Update',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachPreview(String path, VoidCallback onRemove) {
    final isImage = ['.jpg', '.jpeg', '.png', '.gif', '.webp']
        .contains(p.extension(path).toLowerCase());
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: isImage
              ? Image.file(File(path),
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink())
              : Container(
                  width: double.infinity,
                  height: 80,
                  color: const Color(0xFF1565C0).withValues(alpha: 0.07),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.insert_drive_file_outlined,
                          color: const Color(0xFF1565C0), size: 32),
                      const SizedBox(height: 6),
                      Text(p.basename(path),
                          style: const TextStyle(
                              color: Color(0xFF1565C0), fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1),
                    ],
                  ),
                ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              decoration: const BoxDecoration(
                  color: Colors.black54, shape: BoxShape.circle),
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isNumber = false,
    String? error,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF1565C0)),
        labelText: label,
        errorText: error,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Split into active (no timeOut) and completed
    final activeLog = _activityLogs.where((l) => l.timeOut == null).toList();
    final completedLogs =
        _activityLogs.where((l) => l.timeOut != null).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Activity Logs',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Selector<TaskProvider, double>(
            selector: (_, p) => p.totalHours,
            builder: (_, total, __) => Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${total.toStringAsFixed(1)}h total',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: const Color(0xFF1565C0),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Container(
        decoration:
            context.watch<ThemeController>().current.backgroundDecoration,
        child: SafeArea(
          child: _loadingLogs
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : Consumer<TaskProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                          child:
                              CircularProgressIndicator(color: Colors.white));
                    }

                    final hasTasks = provider.tasks.isNotEmpty;
                    final hasActive = activeLog.isNotEmpty;
                    final hasCompleted = completedLogs.isNotEmpty;
                    final hasAny = hasActive || hasCompleted || hasTasks;

                    if (!hasAny) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_toggle_off,
                                size: 72,
                                color: Colors.white.withValues(alpha: 0.3)),
                            const SizedBox(height: 16),
                            Text('No logs yet. Tap + to add!',
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 16)),
                          ],
                        ),
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                      children: [
                        // ── 1. ACTIVE SESSION (always on top) ────────────────
                        if (hasActive) ...[
                          _sectionHeader(Icons.radio_button_checked,
                              'Current Session', Colors.greenAccent),
                          const SizedBox(height: 10),
                          ...activeLog.map((log) => _TimerLogItem(
                                log: log,
                                fmtTime: _fmtTime,
                                fmtDate: _fmtDate,
                                // rebuild every second for live elapsed time
                                now: DateTime.now(),
                                onDelete: () async {
                                  await DatabaseHelper.instance
                                      .deleteActivityLog(log.id!);
                                  _fetchActivityLogs(silent: true);
                                },
                              )),
                          const SizedBox(height: 20),
                        ],

                        // ── 2. COMPLETED TIMER SESSIONS ───────────────────────
                        if (hasCompleted) ...[
                          _sectionHeader(Icons.timer_rounded, 'Timer Sessions',
                              Colors.lightBlueAccent),
                          const SizedBox(height: 10),
                          ...completedLogs.map((log) => _TimerLogItem(
                                log: log,
                                fmtTime: _fmtTime,
                                fmtDate: _fmtDate,
                                now: DateTime.now(),
                                onDelete: () async {
                                  await DatabaseHelper.instance
                                      .deleteActivityLog(log.id!);
                                  _fetchActivityLogs(silent: true);
                                },
                              )),
                          const SizedBox(height: 20),
                        ],

                        // ── 3. MANUAL TASK LOGS ───────────────────────────────
                        if (hasTasks) ...[
                          _sectionHeader(Icons.assignment_outlined, 'Task Logs',
                              Colors.amberAccent),
                          const SizedBox(height: 10),
                          ...provider.tasks.map((task) => _LogItem(
                                task: task,
                                onEdit: () =>
                                    _showForm(context, existing: task),
                                onDelete: () => provider.deleteTask(task.id!),
                              )),
                        ],
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5)),
        const SizedBox(width: 10),
        Expanded(
            child: Divider(color: color.withValues(alpha: 0.3), thickness: 1)),
      ],
    );
  }
}

// ── Timer Session Card ──────────────────────────────────────────────────────

class _TimerLogItem extends StatefulWidget {
  final ActivityLog log;
  final String Function(DateTime) fmtTime;
  final String Function(DateTime) fmtDate;
  final DateTime now;
  final VoidCallback onDelete;

  const _TimerLogItem({
    required this.log,
    required this.fmtTime,
    required this.fmtDate,
    required this.now,
    required this.onDelete,
  });

  @override
  State<_TimerLogItem> createState() => _TimerLogItemState();
}

class _TimerLogItemState extends State<_TimerLogItem> {
  Timer? _ticker;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    // Only tick if session is still active (no timeOut)
    if (widget.log.timeOut == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h == 0) return '${m}m ${s.toString().padLeft(2, '0')}s';
    return '${h}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.log;
    final isActive = log.timeOut == null;
    final duration = isActive
        ? _now.difference(log.timeIn)
        : log.timeOut!.difference(log.timeIn);

    final displayHours =
        log.hoursRendered > 0 ? log.hoursRendered : duration.inSeconds / 3600.0;

    return Dismissible(
      key: Key('alog_${log.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 26),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.greenAccent.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isActive
                ? Colors.greenAccent.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.18),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date + ACTIVE badge
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    color: Colors.white.withValues(alpha: 0.5), size: 13),
                const SizedBox(width: 6),
                Text(widget.fmtDate(log.timeIn),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
                const Spacer(),
                if (isActive) _LiveBadge(),
              ],
            ),
            const SizedBox(height: 12),

            // Time In / Time Out chips
            Row(
              children: [
                Expanded(
                  child: _timeChip(
                    label: 'TIME IN',
                    time: widget.fmtTime(log.timeIn),
                    icon: Icons.login_rounded,
                    color: Colors.greenAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _timeChip(
                    label: 'TIME OUT',
                    time: log.timeOut != null
                        ? widget.fmtTime(log.timeOut!)
                        : '--:--',
                    icon: Icons.logout_rounded,
                    color:
                        log.timeOut != null ? Colors.redAccent : Colors.white30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Live elapsed / total duration
            Row(
              children: [
                Icon(Icons.hourglass_bottom_rounded,
                    color: Colors.white.withValues(alpha: 0.4), size: 14),
                const SizedBox(width: 6),
                Text(
                  isActive
                      ? _fmtDuration(duration) // live countdown
                      : _fmtDuration(duration),
                  style: TextStyle(
                      color: isActive
                          ? Colors.greenAccent.withValues(alpha: 0.9)
                          : Colors.white.withValues(alpha: 0.55),
                      fontSize: 12,
                      fontWeight:
                          isActive ? FontWeight.bold : FontWeight.normal),
                ),
                const Spacer(),
                if (!isActive)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      displayHours < 1.0
                          ? '+${duration.inMinutes}m'
                          : '+${displayHours.toStringAsFixed(2)}h',
                      style: const TextStyle(
                          color: Color(0xFF1565C0),
                          fontWeight: FontWeight.w800,
                          fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeChip({
    required String label,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: color.withValues(alpha: 0.8),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5)),
              Text(time,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Pulsing LIVE badge ───────────────────────────────────────────────────────

class _LiveBadge extends StatefulWidget {
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _opacity = Tween(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.greenAccent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                  color: Colors.greenAccent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            const Text('LIVE',
                style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

// ── Manual Task Card ────────────────────────────────────────────────────────

class _LogItem extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _LogItem(
      {required this.task, required this.onEdit, required this.onDelete});

  bool get _isImage {
    final ext = p.extension(task.attachmentPath ?? '').toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(ext);
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('log_${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 26),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.attachmentPath != null)
              _AttachmentThumbnail(
                  path: task.attachmentPath!, isImage: _isImage),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      task.attachmentPath != null
                          ? Icons.attach_file_rounded
                          : Icons.description_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15),
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.calendar_today_outlined,
                                color: Colors.white.withValues(alpha: 0.45),
                                size: 11),
                            const SizedBox(width: 4),
                            Text(task.dateStr,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    fontSize: 12)),
                          ],
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(task.description,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 11),
                              overflow: TextOverflow.ellipsis),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          task.hours < 1.0
                              ? '+${(task.hours * 60).round()}m'
                              : '+${task.hours.toStringAsFixed(1)}h',
                          style: const TextStyle(
                              color: Color(0xFF1565C0),
                              fontWeight: FontWeight.w800,
                              fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: onEdit,
                        child: const Icon(Icons.edit_outlined,
                            color: Colors.white54, size: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Attachment thumbnail ────────────────────────────────────────────────────

class _AttachmentThumbnail extends StatelessWidget {
  final String path;
  final bool isImage;
  const _AttachmentThumbnail({required this.path, required this.isImage});

  @override
  Widget build(BuildContext context) {
    if (isImage) {
      return GestureDetector(
        onTap: () => _openFullscreen(context),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: Image.file(File(path),
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink()),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file_outlined,
              color: Colors.lightBlueAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(p.basename(path),
                style: const TextStyle(
                    color: Colors.lightBlueAccent, fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          const Icon(Icons.open_in_new_rounded,
              color: Colors.white38, size: 14),
        ],
      ),
    );
  }

  void _openFullscreen(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body:
                Center(child: InteractiveViewer(child: Image.file(File(path)))),
          ),
        ));
  }
}
