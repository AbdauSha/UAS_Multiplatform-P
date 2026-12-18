import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';

export 'screens/home_screen.dart' show HomeScreen;

const _appGreen = Color(0xFF54745D);
const _paper = Color(0xFFF6F5EF);

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _isDarkMode = prefs.getBool('isDarkMode') ?? false);
    }
  }

  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    if (mounted) setState(() => _isDarkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _appGreen,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      surface: _isDarkMode ? const Color(0xFF1D2721) : Colors.white,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UAS Journal',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: _isDarkMode ? const Color(0xFF151D18) : _paper,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent),
      ),
      home: HomeScreen(isDarkMode: _isDarkMode, onThemeChanged: _toggleTheme),
    );
  }
}
