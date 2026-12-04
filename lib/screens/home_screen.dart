import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'adhkar_view.dart';
import 'tasbeeh_view.dart';

class HomeScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final bool darkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const HomeScreen({
    super.key,
    required this.prefs,
    required this.darkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'أذكار الصباح',
    'أذكار المساء',
    'المسبحة',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _titles[_index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: widget.darkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            onPressed: () => widget.onToggleDarkMode(!widget.darkMode),
            icon: Icon(
              widget.darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          AdhkarView(prefs: widget.prefs, period: 'morning'),
          AdhkarView(prefs: widget.prefs, period: 'evening'),
          TasbeehView(prefs: widget.prefs),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny),
            label: 'الصباح',
          ),
          NavigationDestination(
            icon: Icon(Icons.nightlight_outlined),
            selectedIcon: Icon(Icons.nightlight_round),
            label: 'المساء',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app),
            label: 'التسبيح',
          ),
        ],
      ),
    );
  }
}
