import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ForgedApp(prefs: prefs));
}

class ForgedApp extends StatefulWidget {
  final SharedPreferences prefs;
  const ForgedApp({super.key, required this.prefs});

  @override
  State<ForgedApp> createState() => _ForgedAppState();
}

class _ForgedAppState extends State<ForgedApp> {
  static const Color _seed = Color(0xFF1B7F6B);
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.prefs.getBool('dark_mode') ?? false;
  }

  void _setDarkMode(bool value) {
    setState(() => _darkMode = value);
    widget.prefs.setBool('dark_mode', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أذكار الصباح والمساء',
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: HomeScreen(
        prefs: widget.prefs,
        darkMode: _darkMode,
        onToggleDarkMode: _setDarkMode,
      ),
    );
  }
}
