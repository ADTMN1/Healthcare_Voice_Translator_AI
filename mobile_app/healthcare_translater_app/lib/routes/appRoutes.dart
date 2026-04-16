import 'package:flutter/material.dart';
import 'package:healthcare_translater_app/views/home/home_page.dart';
import 'package:healthcare_translater_app/views/home/language_picker_page.dart';
import 'package:healthcare_translater_app/views/auth/login_page.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/login': (context) => const LoginPage(),
  '/': (context) => MyHomePage(title: "Home Page"),
  // Future routes (commented for now)
  '/select_languages': (context) => ChooseLanguagePage(),
  // '/translation': (context) => TranslationSessionPage(),
  // '/profile': (context) => ProfilePage(),
  // '/settings': (context) => SettingsPage(),
};
