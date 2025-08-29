import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../pages/slides.dart';
import '../pages/accueil.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      await Future.wait([
        Future.delayed(const Duration(seconds: 3)),
        SharedPreferences.getInstance(),
      ]).then((results) async {
        final prefs = results[1] as SharedPreferences;

        // Lire les préférences
        final bool isConnected = prefs.getBool('isConnected') ?? false;
        final String? userId = prefs.getString('userId');

        // Vérifier si le widget est toujours monté
        if (!mounted) return;

        // Redirection
        if (isConnected && userId != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AccueilPage(userId: userId)),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => SlidePage()),
          );
        }
      });
    } catch (e) {
      // Gérer les erreurs (exemple : problème d'accès à SharedPreferences)
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SlidePage(),
        ), // Redirection par défaut
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain, // Préserver les proportions
            errorBuilder:
                (context, error, stackTrace) => const Center(
                  child: Icon(Icons.error, color: Colors.red, size: 50),
                ),
          ),
        ],
      ),
    );
  }
}
