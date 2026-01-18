import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/main_menu_screen.dart';
import 'screens/deck_selection_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const MyApp());


}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heads Up MIT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/main-menu': (context) => const MainMenuScreen(),
        '/deck-selection': (context) => const DeckSelectionScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }

}

