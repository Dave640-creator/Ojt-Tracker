import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/theme_controller.dart';
import 'login_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _hoursCtrl = TextEditingController();

  static const Map<String, List<Color>> _gradients = {
    'Blue': [Color(0xFF1E88E5), Color(0xFF0D47A1)],
    'Dark': [Color(0xFF212121), Color(0xFF000000)],
    'Purple': [Color(0xFF7B1FA2), Color(0xFF4A148C)],
    'Teal': [Color(0xFF00897B), Color(0xFF004D40)],
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final req = context.read<ProfileProvider>().requiredHours;
      _hoursCtrl.text = req.toInt().toString();
    });
  }

  @override
  void dispose() {
    _hoursCtrl.dispose();
    super.dispose();
  }

  void _applyTheme(String name) {
    context.read<ThemeController>().setTheme(name);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name theme applied!'),
        backgroundColor: const Color(0xFF1565C0),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveHours() async {
    final hrs = double.tryParse(_hoursCtrl.text.trim());
    if (hrs == null || hrs <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid number greater than 0'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await context.read<ProfileProvider>().updateRequiredHours(hrs);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Target hours updated!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmLogout() {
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

  @override
  Widget build(BuildContext context) {
    final themeName = context.watch<ThemeController>().themeName;
    final gradientColors = _gradients[themeName] ?? _gradients['Blue']!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Settings',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 28),
                _card(
                  title: 'Appearance',
                  icon: Icons.palette_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('App Theme',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13)),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: ThemeController.themes.keys
                            .map((n) => _chip(n, themeName))
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _card(
                  title: 'OJT Goals',
                  icon: Icons.track_changes_rounded,
                  child: Column(
                    children: [
                      Selector<ProfileProvider, double>(
                        selector: (_, p) => p.requiredHours,
                        builder: (_, req, __) => Text(
                          'Current target: ${req.toInt()} hours',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _hoursCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'New Required Total Hours',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(Icons.timer_outlined,
                              color: Colors.white70),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Colors.white24),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Colors.lightBlueAccent),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1565C0),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _saveHours,
                          child: const Text('Update Target',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _card(
                  title: 'About',
                  icon: Icons.info_outline_rounded,
                  child: Column(
                    children: [
                      _aboutRow('Version', '1.0.0'),
                      _aboutRow('Developer', 'OJT Tracker'),
                      _aboutRow('Database', 'SQLite'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Logout section ──────────────────────────────
                _card(
                  title: 'Account',
                  icon: Icons.manage_accounts_outlined,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.redAccent.withValues(alpha: 0.15),
                        foregroundColor: Colors.redAccent.shade100,
                        side: BorderSide(
                            color: Colors.redAccent.withValues(alpha: 0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Logout',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
  }) =>
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.lightBlueAccent, size: 20),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24, color: Colors.white10),
            child,
          ],
        ),
      );

  Widget _chip(String name, String selectedTheme) {
    final sel = selectedTheme == name;
    return ChoiceChip(
      label: Text(
        name,
        style: TextStyle(
          color: sel ? const Color(0xFF1565C0) : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
      selected: sel,
      onSelected: (_) => _applyTheme(name),
      selectedColor: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      side: BorderSide(
        color: sel ? Colors.white : Colors.white.withValues(alpha: 0.4),
        width: 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );
  }

  Widget _aboutRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
        ),
      );
}
