import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Profile',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () => _showEditSheet(context),
          ),
        ],
      ),
      body: Container(
        decoration:
            context.watch<ThemeController>().current.backgroundDecoration,
        child: SafeArea(
          child: Consumer2<ProfileProvider, TaskProvider>(
            builder: (ctx, pp, tp, _) {
              final p = pp.profile;
              final total = tp.totalHours;
              final pct = (total / pp.requiredHours * 100).clamp(0.0, 100.0);
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
                child: Column(
                  children: [
                    // Avatar
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 4),
                            ),
                          ),
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.white,
                            child: Text(
                              p.name.isNotEmpty ? p.name[0].toUpperCase() : 'O',
                              style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1565C0)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(p.name,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(p.course,
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.7))),
                    const SizedBox(height: 20),
                    // Progress bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  '${total.toStringAsFixed(1)} / ${pp.requiredHours.toInt()} hrs',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                              Text('${pct.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Stack(children: [
                            Container(
                              height: 8,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                            FractionallySizedBox(
                              widthFactor: (pct / 100).clamp(0.0, 1.0),
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [
                                    Colors.lightBlueAccent,
                                    Color(0xFF1565C0),
                                  ]),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 6),
                          Text('OJT Progress',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Info tiles
                    _tile('Student ID', p.studentId, Icons.badge_rounded),
                    _tile('School', p.school, Icons.school_outlined),
                    _tile('OJT Company', p.company,
                        Icons.business_center_rounded),
                    _tile('Supervisor', p.supervisor,
                        Icons.supervisor_account_outlined),
                    _tile('Contact', p.contact, Icons.phone_android_outlined),
                    const SizedBox(height: 24),
                    const Divider(color: Colors.white24, thickness: 1),
                    const SizedBox(height: 8),
                    // Only Edit Profile — logout is removed from here
                    _action('Edit Profile', Icons.edit_outlined,
                        () => _showEditSheet(ctx)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tile(String label, String value, IconData icon) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white60, size: 20),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11)),
                Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ],
            ),
          ],
        ),
      );

  Widget _action(String title, IconData icon, VoidCallback onTap,
          {bool isDestructive = false}) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Icon(icon,
            color: isDestructive ? Colors.redAccent.shade100 : Colors.white70),
        title: Text(title,
            style: TextStyle(
                color: isDestructive ? Colors.redAccent.shade100 : Colors.white,
                fontWeight: FontWeight.w500)),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: Colors.white24),
      );

  void _showEditSheet(BuildContext context) {
    final pp = context.read<ProfileProvider>();
    final p = pp.profile;
    final nameCtrl =
        TextEditingController(text: p.name == 'OJT Student' ? '' : p.name);
    final idCtrl =
        TextEditingController(text: p.studentId == 'N/A' ? '' : p.studentId);
    final courseCtrl =
        TextEditingController(text: p.course == 'Not set' ? '' : p.course);
    final schoolCtrl =
        TextEditingController(text: p.school == 'Not set' ? '' : p.school);
    final companyCtrl =
        TextEditingController(text: p.company == 'Not set' ? '' : p.company);
    final supCtrl = TextEditingController(
        text: p.supervisor == 'Not set' ? '' : p.supervisor);
    final contactCtrl =
        TextEditingController(text: p.contact == 'Not set' ? '' : p.contact);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0D47A1),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const Text('Edit Profile',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                _sheetField(nameCtrl, 'Full Name', Icons.person_outline),
                _sheetField(idCtrl, 'Student ID', Icons.badge_outlined),
                _sheetField(courseCtrl, 'Course', Icons.history_edu_rounded),
                _sheetField(schoolCtrl, 'School', Icons.school_outlined),
                _sheetField(companyCtrl, 'OJT Company', Icons.business_rounded),
                _sheetField(
                    supCtrl, 'Supervisor', Icons.supervisor_account_outlined),
                _sheetField(
                    contactCtrl, 'Contact', Icons.phone_android_outlined),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1565C0),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final updated = p.copyWith(
                        name: nameCtrl.text.trim().isEmpty
                            ? 'OJT Student'
                            : nameCtrl.text.trim(),
                        studentId: idCtrl.text.trim().isEmpty
                            ? 'N/A'
                            : idCtrl.text.trim(),
                        course: courseCtrl.text.trim().isEmpty
                            ? 'Not set'
                            : courseCtrl.text.trim(),
                        school: schoolCtrl.text.trim().isEmpty
                            ? 'Not set'
                            : schoolCtrl.text.trim(),
                        company: companyCtrl.text.trim().isEmpty
                            ? 'Not set'
                            : companyCtrl.text.trim(),
                        supervisor: supCtrl.text.trim().isEmpty
                            ? 'Not set'
                            : supCtrl.text.trim(),
                        contact: contactCtrl.text.trim().isEmpty
                            ? 'Not set'
                            : contactCtrl.text.trim(),
                      );
                      await context
                          .read<ProfileProvider>()
                          .saveProfile(updated);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile updated!'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text('Save Changes',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetField(TextEditingController ctrl, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.lightBlueAccent, size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.07),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide:
                const BorderSide(color: Colors.lightBlueAccent, width: 1.5),
          ),
        ),
      ),
    );
  }

  // Logout is still available — called from settings_page.dart
  // ignore: unused_element
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to end your session?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Stay')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              context.read<TaskProvider>().clearTasks();
              context.read<TimerProvider>().reset();
              context.read<ProfileProvider>().clearProfile();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
