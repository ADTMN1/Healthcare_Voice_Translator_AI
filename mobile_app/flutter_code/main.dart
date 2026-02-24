import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/conversation_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(HealthcareTranslatorApp());
}

class HealthcareTranslatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healthcare Translator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: HomeScreen(),
      routes: {
        '/conversation': (context) => ConversationScreen(),
        '/settings': (context) => SettingsScreen(),
      },
    );
  }
}
