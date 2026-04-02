import 'package:flutter/material.dart';
import '../main.dart'; // pour accéder à themeNotifier

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // On utilise ValueListenableBuilder pour suivre themeNotifier
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        final isDark = currentMode == ThemeMode.dark;
        final bgColor = isDark
            ? const Color.fromARGB(255, 64, 64, 64)
            : Colors.white; // vert maître sombre ou blanc
        final textColor = isDark ? Colors.white : Colors.black;
        final buttonColor =
            isDark ? Colors.white : const Color.fromARGB(255, 64, 64, 64);
        final buttonTextColor =
            isDark ? const Color.fromARGB(255, 64, 64, 64) : Colors.white;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Stack(
              children: [
                // Bouton Dark/Light en haut à droite
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    icon: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: textColor,
                      size: 30,
                    ),
                    onPressed: () {
                      themeNotifier.value =
                          isDark ? ThemeMode.light : ThemeMode.dark;
                    },
                  ),
                ),

                // Contenu principal
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.app_registration, size: 100, color: textColor),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          "Bienvenue sur LoyApp !\n\nCette application permet de signaler rapidement des événements importants et de suivre leur statut en temps réel.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: textColor, fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Bouton Login
                      SizedBox(
                        width: 200,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(context, '/login');
                          },
                          icon: Icon(
                            Icons.login,
                            color: buttonTextColor, // ✅ correction
                          ),
                          label: Text(
                            "Se connecter",
                            style: TextStyle(
                                color: buttonTextColor), // ✅ correction
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            foregroundColor: buttonTextColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Bouton Register
                      SizedBox(
                        width: 200,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(context, '/register');
                          },
                          icon: Icon(
                            Icons.person_add,
                            color: buttonTextColor, // ✅ correction
                          ),
                          label: Text(
                            "Créer un compte",
                            style: TextStyle(
                                color: buttonTextColor), // ✅ correction
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            foregroundColor: buttonTextColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
