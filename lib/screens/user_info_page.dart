import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import 'main_screen.dart';

class UserInfoPage extends StatefulWidget {
  final String username;
  const UserInfoPage({super.key, required this.username});

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _supervisorCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _idCtrl, _courseCtrl, _schoolCtrl,
      _companyCtrl, _supervisorCtrl, _contactCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final profile = UserProfile(
      username: widget.username,
      name: _nameCtrl.text.trim().isEmpty
          ? 'OJT Student'
          : _nameCtrl.text.trim(),
      studentId: _idCtrl.text.trim().isEmpty
          ? 'N/A'
          : _idCtrl.text.trim(),
      course: _courseCtrl.text.trim().isEmpty
          ? 'Not set'
          : _courseCtrl.text.trim(),
      school: _schoolCtrl.text.trim().isEmpty
          ? 'Not set'
          : _schoolCtrl.text.trim(),
      company: _companyCtrl.text.trim().isEmpty
          ? 'Not set'
          : _companyCtrl.text.trim(),
      supervisor: _supervisorCtrl.text.trim().isEmpty
          ? 'Not set'
          : _supervisorCtrl.text.trim(),
      contact: _contactCtrl.text.trim().isEmpty
          ? 'Not set'
          : _contactCtrl.text.trim(),
    );
    await context.read<ProfileProvider>().saveProfile(profile);
    await context.read<TaskProvider>().loadTasks();
    await context.read<TimerProvider>().init();
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  Future<void> _skip() async {
    // Load default profile so profile page always has data
    await context
        .read<ProfileProvider>()
        .loadProfile(widget.username);
    await context.read<TaskProvider>().loadTasks();
    await context.read<TimerProvider>().init();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeController>().current;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Student Profile Setup',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _skip,
            child: const Text('Skip',
                style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [appTheme.gradientStart, appTheme.gradientEnd],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: 25, vertical: 10),
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Icon(Icons.assignment_ind_rounded,
                    size: 70, color: Colors.white),
                const SizedBox(height: 10),
                const Text('Tell us about your OJT',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                  'All fields are optional — you can fill them later in Profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter:
                        ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                            color:
                                Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: [
                          _f('Full Name', _nameCtrl,
                              Icons.person_outline),
                          _f('Student ID', _idCtrl,
                              Icons.badge_outlined),
                          _f('Course', _courseCtrl,
                              Icons.history_edu_rounded),
                          _f('School', _schoolCtrl,
                              Icons.school_outlined),
                          _f('OJT Company', _companyCtrl,
                              Icons.business_rounded),
                          _f('Company Supervisor', _supervisorCtrl,
                              Icons.supervisor_account_outlined),
                          _f('Contact Number', _contactCtrl,
                              Icons.phone_android_outlined,
                              type: TextInputType.phone),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saving ? null : _save,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor:
                                    const Color(0xFF1565C0),
                                padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 18),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            15)),
                                elevation: 0,
                              ),
                              child: _saving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child:
                                          CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Color(
                                                  0xFF1565C0)),
                                    )
                                  : const Text('COMPLETE SETUP',
                                      style: TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 16,
                                          letterSpacing: 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
        ),
    );
  }

  Widget _f(String label, TextEditingController ctrl,
      IconData icon,
      {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon:
              Icon(icon, color: Colors.lightBlueAccent, size: 21),
          labelText: label,
          labelStyle: const TextStyle(
              color: Colors.white70, fontSize: 14),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
                color: Colors.lightBlueAccent, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
              vertical: 16, horizontal: 18),
        ),
    )
    );
  }
}
