import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/main_screen.dart';
import 'providers/task_provider.dart';
import 'providers/timer_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: Consumer<ThemeController>(
        builder: (_, tc, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'OJT Tracker',
          theme: tc.theme,
          home: const MainScreen(),
        ),
      ),
    );
  }
}
