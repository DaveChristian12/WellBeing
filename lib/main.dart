import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'package:provider/provider.dart';
//import 'provider/menu_provider.dart'; // Importer l'écran d'inscription

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WellBeing App',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // On démarre sur la page d'inscription
      home: WelcomePage(),
    );
  }
}
