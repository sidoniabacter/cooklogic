import 'package:material_ui/material_ui.dart';

import 'models/user.dart';
import 'screens/ingredients_screen.dart';
import 'screens/recipes_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/add_recipe_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/start_page.dart';
import 'screens/shop_screen.dart';
import 'screens/seasonal_screen.dart';
import 'theme/game_theme.dart';
import 'widgets/game_header.dart';
import 'utils/game_state.dart';
import 'utils/user_storage.dart';
import 'utils/recipe_storage.dart';
import 'utils/app_localization.dart';
import 'utils/localization_refresh.dart';
import 'widgets/language_selector.dart';
import 'data/sample_data.dart';

/// Pointul de intrare principal pentru aplicația CookLogic
///
/// CookLogic este o aplicație de rețete care îi ajută pe utilizatori să găsească
/// rețete pe care le pot prepara cu ingredientele pe care le au la îndemână.
/// Această versiune are o temă asemănătoare unui joc!

/// Pornește aplicația: inițializează binding-ul Flutter, încarcă localizarea
/// și rulează widget-ul rădăcină [CookLogicApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocalization.load();
  runApp(const CookLogicApp());
}

///DEBUG: previzualizarea paletei de culori

//void main() {
// DEBUG: boost temporar de XP pentru previzualizarea paletei Basil & Herb — verde
// GameState.addPoints(9999);
// GameTheme.syncLevel(GameState.level);

// runApp(const CookLogicApp());

//Debug temporar pentru Tomato Herb (roșu)
// GameState.addPoints(44999);
// GameTheme.syncLevel(GameState.level);

// runApp(const CookLogicApp());

// //Debug temporar pentru Ceramic Tile (albastru)
// GameState.addPoints(189999);
// GameTheme.syncLevel(GameState.level);

// runApp(const CookLogicApp());

// //Debug temporar pentru Saffron Gold (galben)
// GameState.addPoints(434999);
// GameTheme.syncLevel(GameState.level);

// runApp(const CookLogicApp());
//}

/// Widget-ul rădăcină pentru aplicația CookLogic
class CookLogicApp extends StatefulWidget {
  const CookLogicApp({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<CookLogicApp> createState() => _CookLogicAppState();
}

/// Clasa _CookLogicAppState reconstruiește aplicația când nivelul
/// jucătorului se schimbă, astfel încât paleta de culori a rangului
/// de bucătărie să se aplice imediat.
class _CookLogicAppState extends State<CookLogicApp> with LocalizationRefreshMixin<CookLogicApp> {
  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    GameState.levelNotifier.addListener(_onLevelChanged);
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    GameState.levelNotifier.removeListener(_onLevelChanged);
    super.dispose();
  }

  /// Actualizează paleta rangului activ și reconstruiește întreaga aplicație
  void _onLevelChanged() {
    GameTheme.syncLevel(GameState.level);
    if (mounted) setState(() {});
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return MaterialApp(
      title: tr('CookLogic - The Recipe Game'),
      debugShowCheckedModeBanner: false,
      theme: GameTheme.themeData,
      // Define named routes
      routes: {
        '/': (context) => const StartPage(),
        '/login': (context) => const LoginScreen(),
        '/ingredients': (context) => const IngredientsPage(),
        '/profile': (context) => ProfileScreen(
          user: ModalRoute.of(context)!.settings.arguments as User,
        ),
        '/add-recipe': (context) => AddRecipeScreen(
          userId: ModalRoute.of(context)!.settings.arguments as String,
        ),
        '/achievements': (context) => const AchievementsScreen(),
        '/shop': (context) => const ShopScreen(),
        '/seasonal': (context) => SeasonalScreen(
          seasonKey:
              ModalRoute.of(context)!.settings.arguments as String? ??
              (GameTheme.seasonalAccent?.key ?? 'winter'),
        ),
      },
      initialRoute: '/',
    );
  }
}

/// Pagina principală care gestionează starea ingredientelor selectate
/// și coordonează între ecranele de ingrediente și rețete
class IngredientsPage extends StatefulWidget {
  const IngredientsPage({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<IngredientsPage> createState() => _IngredientsPageState();
}

/// Clasa _IngredientsPageState encapsulează datele sau comportamentul asociate acestei entități.
class _IngredientsPageState extends State<IngredientsPage>
    with LocalizationRefreshMixin<IngredientsPage> {
  // Starea ID-urilor ingredientelor selectate
  List<String> _selectedIngredientIds = [];

  // Indicele ecranului curent (0 = ingrediente, 1 = rețete)
  int _currentIndex = 0;

  // Ingredientul ales din frigider pentru modul „gătește cu acesta”
  String? _useItUpIngredientId;

  // Asigură aplicarea o singură dată a indexului de tab din argumentul rutei
  bool _initialTabApplied = false;

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    _loadStartupData();
  }

  /// Restaurează rețetele și ingredientele contribuite, apoi încarcă
  /// progresul salvat al jocului pentru utilizatorul autentificat, pentru ca
  /// ambele să supraviețuiască unei reporniri a aplicației
  Future<void> _loadStartupData() async {
    // Readuce contribuțiile salvate în SampleData, înainte ca listele de
    // rețete și ingrediente să fie citite de interfață
    final savedIngredients = await RecipeStorage.loadIngredients();
    for (final ingredient in savedIngredients) {
      SampleData.restoreIngredient(ingredient);
    }
    final savedRecipes = await RecipeStorage.loadRecipes();
    for (final recipe in savedRecipes) {
      SampleData.addRecipe(recipe);
    }

    final user = await UserStorage.loadCurrentUser();
    if (user == null) {
      if (mounted) setState(() {});
      return;
    }
    await GameState.loadProgress(user.id);
    // Marchează activitatea zilei pentru streak-ul calendarului
    GameState.recordDailyActivity();
    if (mounted) setState(() {});
  }

  @override
  /// Reactualizează starea când dependențele widget-ului se schimbă.
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialTabApplied) {
      _initialTabApplied = true;
      // Argument int opțional = tab-ul de la care se pornește (folosit la
      // redeschiderea ecranelor principale din ecranul de profil, după autentificare)
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is int && arg == 1) {
        _currentIndex = arg;
      }
    }
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? tr('Collect Ingredients')
              : tr('Discover Recipes ({count})', <String, Object?>{
                  'count': _selectedIngredientIds.length,
                }),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageSelector(),
          ),
          // Adaugă butonul de profil
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => _navigateToLogin(context),
            tooltip: tr('Profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Antetul jocului
          GameHeader(selectedIngredientCount: _selectedIngredientIds.length),

          // Conținutul principal
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                // Ecranul de ingrediente
                IngredientsScreen(
                  selectedIngredientIds: _selectedIngredientIds,
                  isActive: _currentIndex == 0,
                  onIngredientsChanged: (selectedIds) {
                    setState(() {
                      _selectedIngredientIds = selectedIds;
                    });
                  },
                  onCookWithIngredient: (ingredientId) {
                    setState(() {
                      _useItUpIngredientId = ingredientId;
                      _currentIndex = 1;
                    });
                  },
                ),
                // Ecranul de rețete
                RecipesScreen(
                  selectedIngredientIds: _selectedIngredientIds,
                  isActive: _currentIndex == 1,
                  useItUpIngredientId: _useItUpIngredientId,
                  onUseItUpCleared: () {
                    setState(() {
                      _useItUpIngredientId = null;
                    });
                  },
                  onIngredientAdded: (ingredientId) {
                    setState(() {
                      if (!_selectedIngredientIds.contains(ingredientId)) {
                        _selectedIngredientIds.add(ingredientId);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 && _selectedIngredientIds.isNotEmpty
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.search),
              label: Text(tr('Find Recipes')),
              onPressed: () {
                setState(() {
                  _currentIndex = 1;
                });
              },
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // Nu permite comutarea la rețete dacă nu e selectat niciun ingredient
          if (index == 1 && _selectedIngredientIds.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(tr('⚠️ Select at least one ingredient first!')),
                duration: Duration(seconds: 2),
                backgroundColor: GameTheme.orange500,
              ),
            );
            return;
          }

          setState(() {
            _currentIndex = index;
          });
        },
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.kitchen),
            label: tr('Ingredients'),
          ),

          BottomNavigationBarItem(
            icon: const Icon(Icons.restaurant_menu),
            label: tr('Recipes'),
          ),
        ],
      ),
    );
  }

  /// Navighează la ecranul de autentificare, apoi la profil dacă utilizatorul există
  Future<void> _navigateToLogin(BuildContext context) async {
    final user = await UserStorage.loadCurrentUser();

    if (!context.mounted) return;

    if (user == null) {
      Navigator.pushNamed(context, '/login');
      return;
    }

    final result = await Navigator.pushNamed(
      context,
      '/profile',
      arguments: user,
    );
    // Întoarcerea cu `true` înseamnă „înapoi la rețete", utilizatorul rămânând autentificat
    if (result == true && mounted) {
      setState(() {
        _currentIndex = 1;
      });
    }
  }
}
