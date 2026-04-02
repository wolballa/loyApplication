// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../main.dart'; // pour accéder à themeNotifier

// class RegisterPage extends StatefulWidget {
//   const RegisterPage({super.key});

//   @override
//   State<RegisterPage> createState() => _RegisterPageState();
// }

// class _RegisterPageState extends State<RegisterPage>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _confirmController = TextEditingController();

//   bool _isLoading = false;
//   bool _obscurePassword = true;
//   bool _obscureConfirm = true;

//   late AnimationController _controller;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 800));

//     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
//     _slideAnimation =
//         Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
//             .animate(_controller);

//     _controller.forward();
//   }

//   Future<void> register() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     String apiUrl = dotenv.env['API_URL']! + '/register/';

//     try {
//       final response = await http.post(
//         Uri.parse(apiUrl),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'full_name': _nameController.text,
//           'email': _emailController.text,
//           'password': _passwordController.text,
//         }),
//       );

//       setState(() => _isLoading = false);

//       if (response.statusCode == 201) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Inscription réussie !')),
//         );
//         Navigator.pushReplacementNamed(context, '/login');
//       } else {
//         final data = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(data['detail'] ?? 'Erreur lors de l’inscription')),
//         );
//       }
//     } catch (e) {
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur serveur: $e')),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     _nameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ValueListenableBuilder<ThemeMode>(
//       valueListenable: themeNotifier,
//       builder: (context, currentMode, _) {
//         final isDark = currentMode == ThemeMode.dark;
//         final bgColor = isDark ? const Color.fromARGB(255, 64, 64, 64) : Colors.white;
//         final textColor = isDark ? Colors.white : Colors.black;
//         final cardColor = isDark ? Colors.white : const Color.fromARGB(255, 64, 64, 64);
//         final cardTextColor = isDark ? const Color.fromARGB(255, 64, 64, 64) : Colors.white;

//         return Scaffold(
//           resizeToAvoidBottomInset: false,
//           backgroundColor: bgColor,
//           body: Center(
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: SlideTransition(
//                 position: _slideAnimation,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Card(
//                     color: cardColor,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20)),
//                     elevation: 12,
//                     child: Padding(
//                       padding: const EdgeInsets.all(25),
//                       child: Form(
//                         key: _formKey,
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.person_add, size: 60, color: cardTextColor),
//                             const SizedBox(height: 10),
//                             Text(
//                               "Créer un compte",
//                               style: TextStyle(
//                                   fontSize: 26,
//                                   fontWeight: FontWeight.bold,
//                                   color: cardTextColor),
//                             ),
//                             const SizedBox(height: 20),
//                             TextFormField(
//                               controller: _nameController,
//                               validator: (value) {
//                                 if (value == null || value.isEmpty)
//                                   return "Nom complet requis";
//                                 return null;
//                               },
//                               decoration: InputDecoration(
//                                 labelText: 'Nom complet',
//                                 prefixIcon: Icon(Icons.person, color: cardTextColor),
//                                 border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(12)),
//                               ),
//                               style: TextStyle(color: textColor),
//                             ),
//                             const SizedBox(height: 15),
//                             TextFormField(
//                               controller: _emailController,
//                               validator: (value) {
//                                 if (value == null || value.isEmpty)
//                                   return "Email requis";
//                                 if (!value.contains('@')) return "Email invalide";
//                                 return null;
//                               },
//                               decoration: InputDecoration(
//                                 labelText: 'Email',
//                                 prefixIcon: Icon(Icons.email, color: cardTextColor),
//                                 border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(12)),
//                               ),
//                               style: TextStyle(color: textColor),
//                             ),
//                             const SizedBox(height: 15),
//                             TextFormField(
//                               controller: _passwordController,
//                               obscureText: _obscurePassword,
//                               validator: (value) {
//                                 if (value == null || value.isEmpty)
//                                   return "Mot de passe requis";
//                                 if (value.length < 6) return "Min 6 caractères";
//                                 return null;
//                               },
//                               decoration: InputDecoration(
//                                 labelText: 'Mot de passe',
//                                 prefixIcon: Icon(Icons.lock, color: cardTextColor),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(_obscurePassword
//                                       ? Icons.visibility
//                                       : Icons.visibility_off,
//                                       color: cardTextColor),
//                                   onPressed: () => setState(
//                                       () => _obscurePassword = !_obscurePassword),
//                                 ),
//                                 border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(12)),
//                               ),
//                               style: TextStyle(color: textColor),
//                             ),
//                             const SizedBox(height: 15),
//                             TextFormField(
//                               controller: _confirmController,
//                               obscureText: _obscureConfirm,
//                               validator: (value) {
//                                 if (value == null || value.isEmpty)
//                                   return "Confirmation requise";
//                                 if (value != _passwordController.text)
//                                   return "Les mots de passe ne correspondent pas";
//                                 return null;
//                               },
//                               decoration: InputDecoration(
//                                 labelText: 'Confirmer mot de passe',
//                                 prefixIcon:
//                                     Icon(Icons.lock_outline, color: cardTextColor),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(_obscureConfirm
//                                       ? Icons.visibility
//                                       : Icons.visibility_off,
//                                       color: cardTextColor),
//                                   onPressed: () => setState(
//                                       () => _obscureConfirm = !_obscureConfirm),
//                                 ),
//                                 border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(12)),
//                               ),
//                               style: TextStyle(color: textColor),
//                             ),
//                             const SizedBox(height: 25),
//                             SizedBox(
//                               width: double.infinity,
//                               height: 50,
//                               child: ElevatedButton.icon(
//                                 onPressed: _isLoading ? null : register,
//                                 icon: _isLoading
//                                     ? const SizedBox(
//                                         width: 24,
//                                         height: 24,
//                                         child: CircularProgressIndicator(
//                                           color: Colors.white,
//                                           strokeWidth: 2,
//                                         ),
//                                       )
//                                     : const Icon(Icons.person_add),
//                                 label: const Text("Inscription"),
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: cardTextColor,
//                                   foregroundColor: cardColor,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Text(
//                                   "Déjà un compte ? ",
//                                   style: TextStyle(fontSize: 14, color: textColor),
//                                 ),
//                                 IconButton(
//                                   onPressed: () {
//                                     Navigator.pushNamed(context, '/login');
//                                   },
//                                   icon: Icon(Icons.login, color: cardTextColor),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../main.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
            .animate(_controller);

    _controller.forward();
  }

  // ✅ Fonction réutilisable pour les champs
  InputDecoration customInput(String label, IconData icon, Color color) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: color),
      prefixIcon: Icon(icon, color: color),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String apiUrl = dotenv.env['API_URL']! + '/register/';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': _nameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
        }),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inscription réussie !')),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(data['detail'] ?? 'Erreur lors de l’inscription')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur serveur: $e')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        final isDark = currentMode == ThemeMode.dark;

        final bgColor =
            isDark ? const Color.fromARGB(255, 64, 64, 64) : Colors.white;

        final textColor = isDark ? Colors.white : Colors.black;

        final cardColor =
            isDark ? Colors.white : const Color.fromARGB(255, 64, 64, 64);

        final cardTextColor =
            isDark ? const Color.fromARGB(255, 64, 64, 64) : Colors.white;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: bgColor,
          body: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 12,
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_add,
                                size: 60, color: cardTextColor),
                            const SizedBox(height: 10),
                            Text(
                              "Créer un compte",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: cardTextColor,
                              ),
                            ),
                            const SizedBox(height: 20),

                            /// NOM
                            TextFormField(
                              controller: _nameController,
                              decoration: customInput(
                                  'Nom complet', Icons.person, cardTextColor),
                              style: TextStyle(color: cardTextColor),
                              cursorColor: cardTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Nom complet requis";
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 15),

                            /// EMAIL
                            TextFormField(
                              controller: _emailController,
                              decoration: customInput(
                                  'Email', Icons.email, cardTextColor),
                              style: TextStyle(color: cardTextColor),
                              cursorColor: cardTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Email requis";
                                }
                                if (!value.contains('@')) {
                                  return "Email invalide";
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 15),

                            /// PASSWORD
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: customInput(
                                      'Mot de passe', Icons.lock, cardTextColor)
                                  .copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: cardTextColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              style: TextStyle(color: cardTextColor),
                              cursorColor: cardTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Mot de passe requis";
                                }
                                if (value.length < 6) {
                                  return "Min 6 caractères";
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 15),

                            /// CONFIRM PASSWORD
                            TextFormField(
                              controller: _confirmController,
                              obscureText: _obscureConfirm,
                              decoration: customInput('Confirmer mot de passe',
                                      Icons.lock_outline, cardTextColor)
                                  .copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: cardTextColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirm = !_obscureConfirm;
                                    });
                                  },
                                ),
                              ),
                              style: TextStyle(color: cardTextColor),
                              cursorColor: cardTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Confirmation requise";
                                }
                                if (value != _passwordController.text) {
                                  return "Les mots de passe ne correspondent pas";
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 25),

                            /// BUTTON
                            SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: _isLoading ? null : register,
                                  icon: _isLoading
                                      ? SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color:
                                                cardColor, // ✅ correction ici
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Icon(Icons.person_add,
                                          color: cardColor), // ✅ forcer couleur
                                  label: Text(
                                    "Inscription",
                                    style: TextStyle(
                                        color: cardColor), // ✅ forcer texte
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: cardTextColor,
                                    foregroundColor: cardColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                )),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Déjà un compte ? ",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: cardTextColor,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/login');
                                  },
                                  icon: Icon(Icons.login, color: cardTextColor),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
