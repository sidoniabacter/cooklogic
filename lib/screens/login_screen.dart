import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../models/user.dart';
import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/game_state.dart';
import '../utils/user_storage.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';

/// Ecran simplu de autentificare, care cere doar un nume de utilizator
///
/// Creează un profil de utilizator dacă acesta nu există
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Clasa _LoginScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _LoginScreenState extends State<LoginScreen> with ArrowKeyScrolling<LoginScreen>,
    LocalizationRefreshMixin<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();

  // Controler de scroll, pentru ca tastele săgeată să poată derula formularul
  // când câmpul de nume de utilizator nu are cursorul
  final ScrollController _scrollController = ScrollController();

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    registerArrowKeyScrolling();

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowDown,
      _scrollController,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowUp,
      _scrollController,
    );
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();

    _usernameController.dispose();
    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Login to CookLogic')),
      ),
      body: Center(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(24.0),
          child: StaggeredEntrance(
            index: 0,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Iconiță
                      Icon(
                        Icons.person,
                        size: 80,
                        color: GameTheme.orange500,
                      ),

                      const SizedBox(height: 20),

                      // Titlu
                      Text(
                        tr('Welcome to CookLogic'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: GameTheme.orange500,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        tr('Add your own recipes and share with the community'),
                        style: const TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 24),

                      // Câmpul de nume de utilizator
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: tr('Username'),
                          hintText: tr('Enter your username'),
                          prefixIcon: const Icon(Icons.person_outline),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return tr('Please enter a username');
                          }
                          if (value.trim().length < 2) {
                            return tr('Username must be at least 2 characters');
                          }
                          if (value.trim().length > 20) {
                            return tr('Username must be at most 20 characters');
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      // Butonul de autentificare
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GameTheme.orange500,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            tr('Login'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Gestionează autentificarea
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();

    // Verifică dacă utilizatorul există deja
    final existingUsers = await UserStorage.getAllUsers();
    final existingUser = existingUsers.where((user) => user.name == username).firstOrNull;

    User user;
    if (existingUser != null) {
      // Folosește utilizatorul existent
      user = existingUser;
    } else {
      // Creează un utilizator nou
      user = User(
        id: const Uuid().v4(),
        name: username,
      );
    }
    await UserStorage.loginUser(user);
    // Încarcă XP-ul, nivelul și realizările salvate ale utilizatorului (proaspete, dacă e nou)
    await GameState.loadProgress(user.id);

    if (mounted) {
      // Navighează la ecranul de profil
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/profile',
        (route) => false, // Șterge toate rutele anterioare
        arguments: user,
      );
    }
  }
}
