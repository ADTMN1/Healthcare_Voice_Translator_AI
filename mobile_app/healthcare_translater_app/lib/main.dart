import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:healthcare_translater_app/routes/appRoutes.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: false, // set false to disable preview
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      title: 'Health Care Languages Translater.',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: appRoutes,
    );
    
  }
}
