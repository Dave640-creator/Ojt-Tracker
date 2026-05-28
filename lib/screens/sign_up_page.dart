import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_controller.dart';
import '../database/database_helper.dart';
import '../utils/validators.dart';
import 'user_info_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showPass = false;
  bool _loading = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    final u = _usernameCtrl.text.trim();
    final p = _passwordCtrl.text.trim();
    final c = _confirmCtrl.text.trim();

    final userErr = Validators.validateRequired(u, 'Username');
    if (userErr != null) { _snack(userErr); return; }
    final passErr = Validators.validatePassword(p);
    if (passErr != null) { _snack(passErr); return; }
    if (p != c) { _snack('Passwords do not match'); return; }

    setState(() => _loading = true);
    final exists = await DatabaseHelper.instance.usernameExists(u);
    if (exists) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack('Username already taken');
      return;
    }

    final ok = await DatabaseHelper.instance.registerUser(u, p);
    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UserInfoPage(username: u),
        ),
      );
    } else {
      _snack('Registration failed. Try again.');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeController>().current;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [appTheme.gradientStart, appTheme.gradientEnd],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter:
                      ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle),
                          child: const Icon(
                              Icons.person_add_rounded,
                              size: 40,
                              color: Color(0xFF1565C0)),
                        ),
                        const SizedBox(height: 20),
                        const Text('Create Account',
                            style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 6),
                        const Text(
                            'Join us to start tracking your hours',
                            style: TextStyle(
                                color: Colors.white60,
                                fontSize: 14)),
                        const SizedBox(height: 30),
                        _field(_usernameCtrl, 'Choose a Username',
                            Icons.person_outline),
                        const SizedBox(height: 15),
                        _field(_passwordCtrl, 'Create Password',
                            Icons.lock_outline,
                            isPassword: true),
                        const SizedBox(height: 15),
                        _field(_confirmCtrl, 'Confirm Password',
                            Icons.check_circle_outline,
                            isPassword: true),
                        const SizedBox(height: 35),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor:
                                  const Color(0xFF1565C0),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15)),
                              elevation: 0,
                            ),
                            onPressed: _loading ? null : _signup,
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child:
                                        CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color:
                                                Color(0xFF1565C0)),
                                  )
                                : const Text('GET STARTED',
                                    style: TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                        fontSize: 16)),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                              'Already have an account? Login',
                              style: TextStyle(
                                  color: Colors.white70)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        ),
    );
  }

  Widget _field(
      TextEditingController ctrl, String hint, IconData icon,
      {bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword && !_showPass,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.08),
        prefixIcon:
            Icon(icon, color: Colors.lightBlueAccent, size: 20),
        hintText: hint,
        hintStyle:
            const TextStyle(color: Colors.white38, fontSize: 14),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    _showPass
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.white38),
                onPressed: () =>
                    setState(() => _showPass = !_showPass),
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide:
              BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
              color: Colors.lightBlueAccent, width: 1.5),
        ),
      ),
    );
  }
}
