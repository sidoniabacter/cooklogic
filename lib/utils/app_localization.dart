import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'my_memory_translation.dart';

const String englishLocale = 'en';
const String romanianLocale = 'ro';
const List<String> supportedLocales = <String>[englishLocale, romanianLocale];

/// Translates a user-facing English source string into the active locale.
///
/// English source strings are used as keys so the default UI remains unchanged.
/// Romanian overrides live in [AppLocalization._romanianMessages]. Placeholders
/// use the form {name} and are replaced from [arguments].
String tr(String english, [Map<String, Object?> arguments = const <String, Object?>{}]) {
  return AppLocalization.translate(english, arguments);
}

/// Translates user-added content while preserving its saved source text.
String trCustomContent(String text) {
  if (AppLocalization.hasDictionaryEntry(text)) {
    return AppLocalization.translateDictionary(text);
  }
  return MyMemoryTranslation.translate(text, AppLocalization.locale);
}

/// Localizes a quantity for display without changing its stored value.
///
/// Known complete quantities and unit tokens use the synchronous dictionary.
/// Unknown custom quantities use one simple translation request.
String trQuantity(String quantity) {
  if (AppLocalization.hasDictionaryEntry(quantity)) {
    return AppLocalization.translateDictionary(quantity);
  }
  if (AppLocalization.locale == romanianLocale) {
    final match = RegExp(r'^(.*\S)\s+(\S+)$').firstMatch(quantity);
    if (match != null) {
      final unit = match.group(2)!;
      if (AppLocalization.hasDictionaryEntry(unit)) {
        return '${match.group(1)} ${AppLocalization.translateDictionary(unit)}';
      }
    }
  }
  return trCustomContent(quantity);
}

/// Owns CookLogic's persisted language preference and translation lookup.
class AppLocalization {
  static const String _storageKey = 'cooklogic_language';

  static String _locale = englishLocale;

  /// Notifies listeners when the active language changes.
  static final ValueNotifier<String> localeNotifier = ValueNotifier<String>(englishLocale);

  static String get locale => _locale;

  /// Returns a dictionary translation without starting a background request.
  static String translateDictionary(String english) {
    return _locale == romanianLocale ? _romanianMessages[english] ?? english : english;
  }

  /// Whether the exact source string has a synchronous dictionary entry.
  static bool hasDictionaryEntry(String english) {
    return _romanianMessages.containsKey(english);
  }

  /// Loads the saved language, falling back to English for missing or invalid
  /// values.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_storageKey);
    _setLocale(
      supportedLocales.contains(savedLocale) ? savedLocale! : englishLocale,
    );
  }

  /// Changes the active language and persists the choice on the device.
  static Future<void> setLocale(String locale) async {
    if (!supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported language');
    }

    _setLocale(locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, locale);
  }

  static void _setLocale(String locale) {
    if (_locale == locale) return;
    _locale = locale;
    localeNotifier.value = locale;
  }

  /// Returns the dictionary translation, falling back to the source string.
  static String translate(
    String english, [
    Map<String, Object?> arguments = const <String, Object?>{},
  ]) {
    var text = _locale == romanianLocale ? _romanianMessages[english] ?? english : english;

    for (final entry in arguments.entries) {
      text = text.replaceAll('{${entry.key}}', entry.value.toString());
    }
    return text;
  }

  // Romanian overrides are keyed by the exact English source string. The dictionary
  // covers the built-in UI text plus the built-in recipe and ingredient catalog
  // (lib/data/sample_data.dart), achievements, cosmetics, rank names, chef titles
  // and season labels (lib/utils/game_state.dart, lib/theme/game_theme.dart).
  // Custom user-contributed text uses the lightweight session translator and
  // keeps its original saved source until a translation is available.
  static const Map<String, String> _romanianMessages = <String, String>{
    'Select language': 'Selectează limba',
    'CookLogic': 'CookLogic',
    'CookLogic - The Recipe Game': 'CookLogic - Jocul rețetelor',
    'Create recipes with the ingredients you have on hand':
        'Creează rețete cu ingredientele pe care le ai la dispoziție',
    'Become a master chef! Collect ingredients, unlock recipes, and earn points as you discover delicious meals using what you already have in your kitchen.': 'Devino un maestru bucătar! Adună ingrediente, deblochează rețete și câștigă puncte descoperind preparate delicioase cu ce ai deja în bucătărie.',
    'PLAY NOW': 'JOACĂ ACUM',
    '⭐ Earn XP': '⭐ Câștigă XP',
    '🏆 Achievements': '🏆 Realizări',
    '🎮 Game Mode': '🎮 Mod joc',
    '👨‍🍳 Level Up': '👨‍🍳 Crește nivelul',
    'Collect Ingredients': 'Adună ingrediente',
    'Profile': 'Profil',
    'Find Recipes': 'Găsește rețete',
    'Ingredients': 'Ingrediente',
    'Recipes': 'Rețete',
    'Discover Recipes ({count})': 'Descoperă rețetele ({count})',
    'Select at least one ingredient first!': 'Selectează mai întâi cel puțin un ingredient!',
    '⚠️ Select at least one ingredient first!': '⚠️ Selectează mai întâi cel puțin un ingredient!',
    'Add New Recipe': 'Adaugă rețetă nouă',
    'Recipe Title': 'Titlu rețetă',
    'e.g., My Famous Pasta': 'ex., Pastele mele faimoase',
    'Please enter a title': 'Introdu un titlu',
    'Description': 'Descriere',
    'Brief description of your recipe': 'Descriere scurtă a rețetei tale',
    'Please enter a description': 'Introdu o descriere',
    'Add Ingredient': 'Adaugă ingredient',
    'No ingredients added yet': 'Încă nu ai adăugat ingrediente',
    'Instructions': 'Instrucțiuni',
    'Step-by-step cooking instructions': 'Instrucțiuni de gătit pas cu pas',
    'Please enter instructions': 'Introdu instrucțiunile',
    'Recipe Details': 'Detalii rețetă',
    'Prep Time (minutes)': 'Timp de pregătire (minute)',
    'e.g., 30': 'ex., 30',
    'Please enter prep time': 'Introdu timpul de pregătire',
    'Please enter a valid number': 'Introdu un număr valid',
    'Servings': 'Porții',
    'e.g., 4': 'ex., 4',
    'Please enter servings': 'Introdu numărul de porții',
    'Category': 'Categorie',
    'Difficulty: {difficulty}': 'Dificultate: {difficulty}',
    'Save Recipe': 'Salvează rețeta',
    'Ingredient': 'Ingredient',
    'e.g., Tomato': 'ex., Roșie',
    'Amount': 'Cantitate',
    'e.g., 2 or 1/3': 'ex., 2 sau 1/3',
    'Unit': 'Unitate',
    'Please add at least one ingredient': 'Adaugă cel puțin un ingredient',
    '✅ Recipe "{title}" saved!': '✅ Rețeta "{title}" a fost salvată!',
    'Use a number like 2, a fraction like 1/3, or a mixed amount like 1 1/3':
        'Folosește un număr precum 2, o fracție precum 1/3 sau o cantitate mixtă precum 1 1/3',
    'A fraction cannot have 0 below the line (like 1/0)':
        'O fracție nu poate avea 0 sub linie (precum 1/0)',
    'Achievements ({unlocked}/{total})': 'Realizări ({unlocked}/{total})',
    'Unlocked': 'Deblocat',
    'Locked': 'Blocat',
    'Start cooking!': 'Începe să gătești!',
    'Step {current} of {total}': 'Pasul {current} din {total}',
    'Pause timer': 'Pauzează cronometrul',
    'Start timer': 'Pornește cronometrul',
    '🎉 Enjoy your meal!': '🎉 Poftă bună!',
    'Prev': 'Înapoi',
    'Next': 'Înainte',
    '🔍 Search ingredients': '🔍 Caută ingrediente',
    'e.g., Egg, Tomato, Chicken': 'ex., Ou, Roșie, Pui',
    'All': 'Toate',
    'Collect ingredients to unlock recipes!': 'Adună ingrediente pentru a debloca rețete!',
    '🎉 {count} ingredients selected!': '🎉 {count} ingrediente selectate!',
    'Login to CookLogic': 'Autentifică-te în CookLogic',
    'Welcome to CookLogic': 'Bine ai venit în CookLogic',
    'Add your own recipes and share with the community':
        'Adaugă-ți propriile rețete și împărtășește-le cu comunitatea',
    'Username': 'Nume de utilizator',
    'Enter your username': 'Introdu numele de utilizator',
    'Please enter a username': 'Introdu un nume de utilizator',
    'Username must be at least 2 characters':
        'Numele de utilizator trebuie să aibă cel puțin 2 caractere',
    'Username must be at most 20 characters':
        'Numele de utilizator trebuie să aibă cel mult 20 de caractere',
    'Login': 'Autentificare',
    '{name} - Profile': '{name} - Profil',
    'Back to recipes': 'Înapoi la rețete',
    'Recipes contributed: {count}': 'Rețete contribuite: {count}',
    'You haven\'t added any recipes yet': 'Nu ai adăugat încă nicio rețetă',
    'Tap the + button to add your first recipe!':
        'Apasă butonul + pentru a-ți adăuga prima rețetă!',
    'My Recipes': 'Rețetele mele',
    'No contributed recipes yet': 'Încă nu ai contribuit cu rețete',
    'Favorites': 'Favorite',
    'Bookmark a recipe to save it here': 'Adaugă o rețetă la favorite pentru a o salva aici',
    '{title} ({count})': '{title} ({count})',
    'Remove from my profile': 'Elimină din profilul meu',
    '{count} min': '{count} min',
    '{count} servings': '{count} porții',
    'Ingredients: {count}': 'Ingrediente: {count}',
    'You can contribute up to 5 recipes. Delete one from your profile first.':
        'Poți contribui cu maximum 5 rețete. Șterge mai întâi una din profilul tău.',
    'Remove recipe': 'Șterge rețeta',
    'Remove "{title}" from your profile? It will still be visible on the recipes screen.': 'Ștergi "{title}" din profilul tău? Rețeta va fi în continuare vizibilă pe ecranul cu rețete.',
    'Cancel': 'Anulează',
    'Remove': 'Șterge',
    'Logout': 'Deconectare',
    'Are you sure you want to logout?': 'Sigur dorești să te deconectezi?',
    'Log in to save favorites': 'Autentifică-te pentru a salva favorite',
    '⭐ Recipe added to favorites!': '⭐ Rețetă adăugată la favorite!',
    'Recipe removed from favorites': 'Rețetă eliminată din favorite',
    'Match': 'Potrivire',
    '{minutes} min': '{minutes} min',
    'Time': 'Timp',
    'Serves': 'Porții',
    'Difficulty': 'Dificultate',
    '📝 Description': '📝 Descriere',
    '🛒 Ingredients': '🛒 Ingrediente',
    '✅ {count} available': '✅ {count} disponibile',
    '➕ {count} needed': '➕ {count} necesare',
    '{name} (substituted)': '{name} (substituit)',
    'Unknown': 'Necunoscut',
    '🛍️ Shopping List': '🛍️ Listă de cumpărături',
    'Show chips': 'Arată ingredientele',
    'Show receipt': 'Arată bonul',
    'You need to buy these ingredients:': 'Trebuie să cumperi aceste ingrediente:',
    'Can substitute: ': 'Poate fi înlocuit cu: ',
    '👨‍🍳 Instructions': '👨‍🍳 Instrucțiuni',
    'Start Cooking!': 'Gătește acum!',
    '🎯 Your Progress': '🎯 Progresul tău',
    '{count} Ingredients': '{count} ingrediente',
    '{count} Recipes': '{count} rețete',
    '{count} Perfect': '{count} perfecte',
    'Level {level}': 'Nivelul {level}',
    '{points} XP': '{points} XP',
    '{count} Badges': '{count} insigne',
    '🔍 Search recipes': '🔍 Caută rețete',
    'e.g., Pancakes, Chicken Stir Fry': 'ex., Clătite, Pui cu legume',
    '🎯 Min Match': '🎯 Potrivire minimă',
    '🔽 Sort by': '🔽 Sortează după',
    'Best Match': 'Potrivire maximă',
    'Name': 'Nume',
    'Prep Time': 'Timp de pregătire',
    '🎮 Select some ingredients to discover recipes!':
        '🎮 Selectează câteva ingrediente pentru a descoperi rețete!',
    '😢 No recipes match your ingredients. Try lowering the match threshold.': '😢 Nicio rețetă nu corespunde ingredientelor selectate. Încearcă să scazi pragul de potrivire.',
    '✨ {count} recipe found!': '✨ {count} rețetă găsită!',
    '✨ {count} recipes found!': '✨ {count} rețete găsite!',
    'No ingredients selected': 'Niciun ingredient selectat',
    'No matching recipes found': 'Nicio rețetă corespunzătoare găsită',
    'Back to Ingredients': 'Înapoi la ingrediente',
    'NEW': 'NOU',
    'All missing ingredients have substitutes': 'Toate ingredientele lipsă au substituenți',
    '{minutes}min': '{minutes}min',
    '➕ Need: {ingredients}': '➕ Necesar: {ingredients}',
    '🍳 Cooking with: {name}': '🍳 Gătești cu: {name}',
    'Clear filter': 'Șterge filtrul',
    '{season} recipes': 'Rețete: {season}',
    'Seasonal': 'De sezon',
    'No seasonal recipes yet': 'Încă nu există rețete de sezon',
    '{category} · {minutes} min · serves {servings}':
        '{category} · {minutes} min · porții: {servings}',
    '{name} purchased!': 'Ai cumpărat {name}!',
    'Not enough coins — you need {count} more': 'Monede insuficiente — îți mai lipsesc {count}',
    'Already owned': 'Deja în posesia ta',
    'Cosmetic Shop': 'Magazin cosmetic',
    'Your coins': 'Monedele tale',
    'Unequip': 'Scoate',
    'In use': 'În uz',
    'Equip': 'Echipează',
    'Sound on — tap to mute': 'Sunet pornit — atinge pentru a dezactiva sunetul',
    'Sound off — tap to unmute': 'Sunet oprit — atinge pentru a activa sunetul',
    'Your coins — tap to open the shop': 'Monedele tale — atinge pentru a deschide magazinul',
    'Level {current} → {next}': 'Nivelul {current} → {next}',
    '{count} Ingredients Selected': '{count} ingrediente selectate',
    'New kitchen unlocked: {rank}': 'Bucătărie nouă deblocată: {rank}',
    'New: {name}': 'Nou: {name}',
    '{count} items · Thank you, come again!': '{count} articole · Mulțumim și așteptăm să revii!',
    '🔥 Streak: {count} day': '🔥 Serie: {count} zi',
    '🔥 Streak: {count} days': '🔥 Serie: {count} zile',
    'Best: {count}': 'Record: {count}',
    'Open the app daily to grow your streak': 'Deschide aplicația zilnic pentru a-ți crește seria',
    '+{count} more in the fridge': '+{count} mai multe în frigider',
    '{name} — tap to put back, hold to cook with it':
        '{name} — atinge pentru a pune la loc, ține apăsat pentru a găti cu el',
    'Your fridge is hungry': 'Frigiderul tău e flămând',
    'Add ingredients below to fill it': 'Adaugă ingrediente mai jos pentru a-l umple',
    'Tap an item to put it back · hold to cook with it':
        'Atinge un articol pentru a-l pune la loc · ține apăsat pentru a găti cu el',
    // --- Built-in ingredient names (lib/data/sample_data.dart) ---
    'Egg': 'Ou',
    'Milk': 'Lapte',
    'Butter': 'Unt',
    'Cheese': 'Brânză',
    'Yogurt': 'Iaurt',
    'Margarine': 'Margarină',
    'Ghee': 'Unt clarifiat (ghee)',
    'Heavy Cream': 'Smântână pentru frișcă',
    'Evaporated Milk': 'Lapte evaporat',
    'Feta Cheese': 'Brânză feta',
    'Mozzarella': 'Mozzarella',
    'Cheddar Cheese': 'Brânză cheddar',
    'Sour Cream': 'Smântână acră',
    'Tomato': 'Roșie',
    'Onion': 'Ceapă',
    'Garlic': 'Usturoi',
    'Lettuce': 'Salată',
    'Carrot': 'Morcov',
    'Potato': 'Cartof',
    'Bell Pepper': 'Ardei gras',
    'Spinach': 'Spanac',
    'Shallot': 'Șalotă',
    'Leek': 'Praz',
    'Sweet Potato': 'Cartof dulce',
    'Parsnip': 'Păstârnac',
    'Kale': 'Varză kale',
    'Swiss Chard': 'Mangold (bete)',
    'Cabbage': 'Varză',
    'Zucchini': 'Dovlecel',
    'Cucumber': 'Castravete',
    'Chicken Breast': 'Piept de pui',
    'Ground Beef': 'Carne de vită tocată',
    'Pork Chop': 'Cotlet de porc',
    'Bacon': 'Bacon',
    'Turkey Breast': 'Piept de curcan',
    'Lamb': 'Miel',
    'Ham': 'Șuncă',
    'All-Purpose Flour': 'Făină universală',
    'White Rice': 'Orez alb',
    'Pasta': 'Paste',
    'Bread': 'Pâine',
    'Corn Starch': 'Amidon de porumb',
    'Quinoa': 'Quinoa',
    'Couscous': 'Couscous',
    'Olive Oil': 'Ulei de măsline',
    'Salt': 'Sare',
    'Black Pepper': 'Piper negru',
    'Sugar': 'Zahăr',
    'Honey': 'Miere',
    'Vegetable Oil': 'Ulei vegetal',
    'Sunflower Oil': 'Ulei de floarea-soarelui',
    'Maple Syrup': 'Sirop de arțar',
    'Soy Sauce': 'Sos de soia',
    'Tomato Paste': 'Pastă de roșii',
    'Tomato Sauce': 'Sos de roșii',
    'Apple': 'Măr',
    'Banana': 'Banană',
    'Lemon': 'Lămâie',
    'Orange': 'Portocală',
    'Pear': 'Pară',
    'Mango': 'Mango',
    'Lime': 'Lime',
    'Grapefruit': 'Grepfrut',
    'Paprika': 'Boia (paprika)',
    'Cinnamon': 'Scorțișoară',
    'Oregano': 'Oregano',
    'Cayenne Pepper': 'Piper cayenne',
    'Chili Powder': 'Chili măcinat',
    'Thyme': 'Cimbru',
    'Basil': 'Busuioc',
    'Marjoram': 'Măghiran',
    'Nutmeg': 'Nucșoară',
    'Allspice': 'Ienibahar',
    'Garlic Powder': 'Pudră de usturoi',
    'Water': 'Apă',
    'Vinegar': 'Oțet',
    'Baking Powder': 'Praf de copt',
    'Baking Soda': 'Bicarbonat de sodiu',

    // --- Ingredient categories ---
    'condiments': 'Uleiuri și condimente',
    'dairy': 'Lactate',
    'fruits': 'Fructe',
    'grains': 'Cereale',
    'meat': 'Carne',
    'other': 'Altele',
    'spices': 'Condimente',
    'vegetables': 'Legume',

    // --- Recipe categories ---
    'breakfast': 'Mic dejun',
    'dessert': 'Desert',
    'dinner': 'Cină',
    'drinks': 'Băuturi',
    'lunch': 'Prânz',

    // --- Recipe titles ---
    'Scrambled Eggs': 'Ouă amestecate',
    'French Omelette': 'Omletă franțuzească',
    'Fluffy Pancakes': 'Clătite pufoase',
    'Zucchini Fritters': 'Chiftele de dovlecel',
    'Grilled Cheese Sandwich': 'Sandviș cald cu brânză',
    'Caesar Salad': 'Salată Cezar',
    'Chicken Stir Fry': 'Pui stir-fry',
    'Homemade Vegetable Soup': 'Supă de legume de casă',
    'Greek Cucumber Salad': 'Salată grecească de castraveți',
    'Spaghetti Bolognese': 'Spaghetti bolognese',
    'Roast Chicken': 'Pui întreg la cuptor',
    'Beef Stew': 'Tocană de vită',
    'Stuffed Bell Peppers with Ground Beef': 'Ardei grași umpluți cu carne de vită tocată',
    'Easy Shepherd\'s Pie': 'Plăcintă shepherd ușoară',
    'One-Pan Chicken Fried Rice': 'Orez prăjit cu pui, într-o singură tigaie',
    'Apple Pie': 'Plăcintă cu mere',
    'Banana Bread': 'Chec cu banane',
    'Fresh Lemonade': 'Limonadă proaspătă',

    // --- Recipe descriptions ---
    'Classic scrambled eggs with a creamy texture': 'Ouă amestecate clasice, cu textură cremoasă',
    'A simple yet elegant French-style omelette': 'O omletă franțuzească simplă, dar elegantă',
    'Light and fluffy pancakes perfect for breakfast':
        'Clătite ușoare și pufoase, perfecte pentru micul dejun',
    'Crispy golden zucchini pancakes - a quick way to use up zucchini':
        'Clătite crocante și aurii de dovlecel - o modalitate rapidă de a folosi dovleceii',
    'Classic comfort food - crispy bread with melted cheese':
        'Mâncare reconfortantă clasică - pâine crocantă cu brânză topită',
    'Fresh romaine lettuce with creamy Caesar dressing':
        'Salată romaine proaspătă cu dressing Cezar cremos',
    'Quick and healthy chicken stir fry with vegetables':
        'Pui stir-fry rapid și sănătos, cu legume',
    'A hearty one-pot vegetable soup, great for using up veggies on hand': 'O supă consistentă de legume, într-o singură oală, perfectă pentru a folosi legumele pe care le ai',
    'A fresh Greek-style salad with crisp cucumber, feta, and lemon-olive oil dressing': 'O salată proaspătă, stil grecesc, cu castravete crocant, feta și dressing de lămâie cu ulei de măsline',
    'Classic Italian pasta with rich meat sauce': 'Paste italiene clasice cu sos bogat de carne',
    'Whole roasted chicken with herbs': 'Pui întreg la cuptor, cu ierburi',
    'Hearty beef stew with vegetables': 'Tocană consistentă de vită cu legume',
    'Bell peppers filled with savory beef and rice, baked in tomato sauce under melted mozzarella': 'Ardei grași umpluți cu carne de vită savuroasă și orez, coapte în sos de roșii, sub mozzarella topită',
    'Classic comfort food - seasoned beef and vegetables under a golden mashed-potato crust': 'Mâncare reconfortantă clasică - carne de vită condimentată și legume sub un strat auriu de piure de cartofi',
    'A fast weeknight fried rice with chicken and vegetables, all done in one pan': 'Un orez prăjit rapid pentru o zi de săptămână, cu pui și legume, gata într-o singură tigaie',
    'Classic American apple pie with flaky crust':
        'Plăcintă americană clasică cu mere, cu crustă friabilă',
    'Moist and delicious banana bread': 'Chec cu banane, umed și delicios',
    'Refreshing homemade lemonade': 'Limonadă de casă, răcoritoare',

    // --- Recipe instructions (full strings) ---
    '1. Whisk eggs with salt and pepper. 2. Melt butter in a pan. 3. Pour eggs and cook on low heat, stirring gently. 4. Serve when eggs are softly set.': '1. Bate ouăle cu sare și piper. 2. Topește unt în tigaie. 3. Toarnă ouăle și gătește la foc mic, amestecând ușor. 4. Servește când ouăle sunt moi și închegate.',
    '1. Whisk eggs with salt and pepper. 2. Melt butter in a non-stick pan. 3. Pour eggs and cook without stirring. 4. Fold and serve.': '1. Bate ouăle cu sare și piper. 2. Topește unt într-o tigaie antiaderentă. 3. Toarnă ouăle și gătește fără să amesteci. 4. Împăturește și servește.',
    '1. Mix dry ingredients. 2. Add wet ingredients and mix. 3. Cook on buttered pan until bubbles form. 4. Flip and cook other side.': '1. Amestecă ingredientele uscate. 2. Adaugă ingredientele lichide și amestecă. 3. Gătește în tigaia unsă cu unt până apar bule. 4. Întoarce și gătește și cealaltă parte.',
    '1. Grate zucchini, salt it, and let sit 10 minutes, then squeeze out the water. 2. Mix with eggs, flour, salt, and pepper into a thick batter. 3. Heat a thin layer of oil in a skillet. 4. Drop spoonfuls of batter and flatten slightly. 5. Fry 2-3 minutes per side until golden. 6. Drain on paper towels and serve warm.': '1. Dă dovlecelul pe răzătoare, sărează-l și lasă-l 10 minute, apoi stoarce apa. 2. Amestecă cu ouă, făină, sare și piper până obții un aluat gros. 3. Încinge un strat subțire de ulei în tigaie. 4. Pune grămăjoare de aluat cu lingura și aplatizează-le ușor. 5. Prăjește 2-3 minute pe fiecare parte, până se rumenesc. 6. Scurge pe șervete de hârtie și servește cald.',
    '1. Butter one side of each bread slice. 2. Place cheese between bread. 3. Grill in pan until golden and cheese is melted.': '1. Unge cu unt o parte a fiecărei felii de pâine. 2. Pune brânză între felii. 3. Prăjește în tigaie până se rumenește și brânza se topește.',
    '1. Wash and dry lettuce. 2. Make dressing with olive oil, lemon, salt, pepper. 3. Toss lettuce with dressing. 4. Top with grated cheese.': '1. Spală și usucă salata. 2. Prepară dressingul cu ulei de măsline, lămâie, sare și piper. 3. Amestecă salata cu dressingul. 4. Presară deasupra brânză rasă.',
    '1. Cut chicken into strips. 2. Heat oil in pan. 3. Stir fry chicken until cooked. 4. Add vegetables and cook until tender. 5. Season with salt and pepper.': '1. Taie puiul fâșii. 2. Încinge uleiul în tigaie. 3. Prăjește puiul amestecând până se pătrunde. 4. Adaugă legumele și gătește până se înmoaie. 5. Condimentează cu sare și piper.',
    '1. Heat olive oil in a large pot and cook the chopped onion about 5 minutes until soft. 2. Add garlic, carrots, and tomato paste; cook 1-2 minutes until fragrant. 3. Stir in diced tomatoes, potatoes, and cabbage, then pour in about 6 cups of water or broth. 4. Season with salt and pepper, bring to a boil, then cover and simmer 25-30 minutes until tender. 5. Taste, adjust seasoning, and serve hot.': '1. Încinge uleiul de măsline într-o oală mare și călește ceapa tocată circa 5 minute, până se înmoaie. 2. Adaugă usturoiul, morcovii și pasta de roșii; gătește 1-2 minute până se aromatizează. 3. Amestecă roșiile cubulețe, cartofii și varza, apoi toarnă circa 6 căni de apă sau supă. 4. Condimentează cu sare și piper, adu la fierbere, apoi acoperă și lasă să fiarbă încet 25-30 de minute, până se înmoaie. 5. Gustă, ajustează condimentele și servește fierbinte.',
    '1. Slice the cucumber and tomatoes thinly and thinly slice the onion. 2. Crumble the feta over the vegetables in a bowl. 3. Whisk lemon juice with olive oil, salt, and pepper. 4. Pour the dressing over the salad, toss gently, and serve cold.': '1. Taie castravetele și roșiile felii subțiri și taie ceapa felii subțiri. 2. Sfărâmă feta deasupra legumelor, într-un bol. 3. Bate sucul de lămâie cu ulei de măsline, sare și piper. 4. Toarnă dressingul peste salată, amestecă ușor și servește rece.',
    '1. Cook pasta. 2. Brown beef in pan. 3. Add onion, garlic, tomato. 4. Simmer sauce. 5. Mix with pasta.': '1. Fierbe pastele. 2. Rumenește carnea de vită în tigaie. 3. Adaugă ceapa, usturoiul și roșiile. 4. Lasă sosul să fiarbă încet. 5. Amestecă cu pastele.',
    '1. Preheat oven. 2. Rub chicken with butter and spices. 3. Roast for 1.5 hours. 4. Rest before serving.': '1. Preîncălzește cuptorul. 2. Unge puiul cu unt și condimente. 3. Coace 1,5 ore. 4. Lasă să se odihnească înainte de a servi.',
    '1. Brown beef in pot. 2. Add vegetables. 3. Cover with water. 4. Simmer for 2 hours. 5. Season to taste.': '1. Rumenește carnea de vită în oală. 2. Adaugă legumele. 3. Acoperă cu apă. 4. Lasă să fiarbă încet 2 ore. 5. Condimentează după gust.',
    '1. Cook the rice until almost done and heat the oven to 190°C. 2. Brown the beef with chopped onion and garlic; drain the fat. 3. Stir in half the tomato sauce and the cooked rice; season with salt and pepper. 4. Cut the tops off the peppers, remove the seeds, and fill them with the beef mixture. 5. Place in a baking dish, pour the remaining sauce around, cover with foil, and bake 35 minutes. 6. Uncover, top with mozzarella, and bake 10 more minutes until melted.': '1. Fierbe orezul până este aproape gata și preîncălzește cuptorul la 190°C. 2. Rumenește carnea de vită cu ceapă tocată și usturoi; scurge grăsimea. 3. Amestecă jumătate din sosul de roșii și orezul fiert; condimentează cu sare și piper. 4. Taie vârfurile ardeilor, scoate semințele și umple-i cu amestecul de carne. 5. Așază într-o tavă, toarnă sosul rămas în jur, acoperă cu folie și coace 35 de minute. 6. Descoperă, pune mozzarella deasupra și mai coace 10 minute, până se topește.',
    '1. Boil the potatoes until tender, then mash with butter and warm milk; season with salt. 2. Brown the beef with chopped onion and sliced carrot; drain the fat. 3. Add about a cup of water, season, and simmer 10 minutes until slightly thickened. 4. Heat the oven to 200°C and spread the beef mixture in a baking dish. 5. Spread the mashed potatoes on top and rough them up with a fork. 6. Bake 20-25 minutes until golden; rest 5 minutes before serving.': '1. Fierbe cartofii până se înmoaie, apoi zdrobește-i cu unt și lapte cald; condimentează cu sare. 2. Rumenește carnea de vită cu ceapă tocată și morcov feliat; scurge grăsimea. 3. Adaugă circa o cană de apă, condimentează și lasă să fiarbă încet 10 minute, până se îngroașă ușor. 4. Încinge cuptorul la 200°C și întinde amestecul de carne într-o tavă. 5. Intinde piureul de cartofi deasupra și zvârle-l ușor cu furculița. 6. Coace 20-25 de minute până se rumenește; lasă 5 minute înainte de a servi.',
    '1. Cook the rice ahead and let it cool - day-old rice works best. 2. Melt butter in a large pan, scramble the eggs, and set aside. 3. Cook the diced chicken with garlic and carrot until done, about 6-8 minutes. 4. Add the rice and soy sauce, stirring and pressing until hot and slightly crispy, about 5 minutes. 5. Return the eggs, season with salt and pepper, toss together, and serve.': '1. Fierbe orezul din timp și lasă-l să se răcească - orezul de ziua trecută funcționează cel mai bine. 2. Topește unt într-o tigaie mare, amestecă ouăle și pune-le deoparte. 3. Gătește puiul cubulețe cu usturoi și morcov până se pătrunde, circa 6-8 minute. 4. Adaugă orezul și sosul de soia, amestecând și presând până se încinge și devine ușor crocant, circa 5 minute. 5. Adaugă înapoi ouăle, condimentează cu sare și piper, amestecă totul și servește.',
    '1. Make crust with flour and butter. 2. Mix apples with sugar and cinnamon. 3. Fill crust with apples. 4. Bake until golden.': '1. Prepară crusta cu făină și unt. 2. Amestecă merele cu zahăr și scorțișoară. 3. Umple crusta cu mere. 4. Coace până se rumenește.',
    '1. Mash bananas. 2. Mix with other ingredients. 3. Pour into pan. 4. Bake for 1 hour.': '1. Zdrobește bananele. 2. Amestecă cu celelalte ingrediente. 3. Toarnă în tavă. 4. Coace 1 oră.',
    '1. Squeeze lemon juice. 2. Mix with sugar and water. 3. Stir until sugar dissolves. 4. Chill and serve.': '1. Stoarce sucul de lămâie. 2. Amestecă cu zahăr și apă. 3. Amestecă bine până nu se mai vede zahăr. 4. Răcește și servește.',

    // --- Complex quantity strings (trQuantity full match) ---
    '1 can (400 g)': '1 conservă (400 g)',
    '1 can (226 g)': '1 conservă (226 g)',
    '1 piece (1.8 kg)': '1 bucată (1,8 kg)',
    '1/2 lemon': '1/2 lămâie',
    'to taste': 'după gust',

    // --- Quantity unit tokens (trQuantity fallback + unit dropdown) ---
    'pieces': 'bucăți',
    'piece': 'bucată',
    'tsp': 'linguriță',
    'tbsp': 'lingură',
    'cup': 'cană',
    'cups': 'căni',
    'ml': 'ml',
    'l': 'l',
    'g': 'g',
    'kg': 'kg',
    'pinch': 'vârf de cuțit',
    'clove': 'cățel',
    'cloves': 'căței',
    'slice': 'felie',
    'slices': 'felii',

    // --- Achievement names and descriptions (lib/utils/game_state.dart) ---
    'First Recipe Found': 'Prima rețetă găsită',
    'Find your first matching recipe': 'Găsește prima ta rețetă potrivită',
    'Perfect Match': 'Potrivire perfectă',
    'Find a recipe with 100% ingredient match':
        'Găsește o rețetă cu potrivire de 100% a ingredientelor',
    'Recipe Collector': 'Colecționar de rețete',
    'Find 5 different recipes': 'Găsește 5 rețete diferite',
    'Ingredient Hunter': 'Vânător de ingrediente',
    'Select 10 different ingredients': 'Selectează 10 ingrediente diferite',
    'Breakfast Master': 'Maestru al micului dejun',
    'Find 3 breakfast recipes': 'Găsește 3 rețete de mic dejun',
    'Quick Cook': 'Gătit rapid',
    'Find 5 recipes under 30 minutes': 'Găsește 5 rețete în mai puțin de 30 de minute',
    'Advanced Chef': 'Bucătar avansat',
    'Find a recipe with difficulty 4.0+': 'Găsește o rețetă cu dificultatea 4.0+',

    // --- Cosmetic names and descriptions (lib/utils/game_state.dart) ---
    'Classic Fridge': 'Frigider clasic',
    'The original orange shelves': 'Rafturile originale portocalii',
    'Mint Shelf': 'Raft mentă',
    'Fresh mint-green shelves': 'Rafturi proaspăt verde-mentă',
    'Sky Blue Shelf': 'Raft albastru-cer',
    'Cool sky-blue shelves': 'Rafturi albastru-cer, răcoroase',
    'Chef Toque': 'Chișcă de bucătar',
    'A chef hat next to your name': 'O chișcă de bucătar lângă numele tău',
    'Golden Crown': 'Coronă de aur',
    'For the head chef only': 'Doar pentru bucătarul șef',
    'Star Magnets': 'Magneti stea',
    'Golden achievement magnets': 'Magneti aurii pentru realizări',

    // --- Rank names (lib/theme/game_theme.dart) ---
    'Sunset Orange': 'Portocaliu apus',
    'Basil & Herb': 'Busuioc și ierburi',
    'Tomato Harvest': 'Recoltă de roșii',
    'Ceramic Tile': 'Placă ceramică',
    'Saffron Gold': 'Aur de șofran',

    // --- Chef titles (lib/utils/game_state.dart) ---
    'Head Chef': 'Bucătar șef',
    'Sous Chef': 'Sous-chef',
    'Line Cook': 'Bucătar de linie',
    'Junior Cook': 'Bucătar junior',
    'Novice Chopper': 'Ucenic tocător',

    // --- Season labels (lib/theme/game_theme.dart) ---
    'Fresh Spring': 'Primăvară proaspătă',
    'Summer Harvest': 'Recoltă de vară',
    'Autumn Harvest': 'Recoltă de toamnă',
    'Cozy Winter': 'Iarnă primititoare',

    // --- XP and lowercase substitution terms (recipe_detail_screen.dart) ---
    'XP': 'XP',
    'butter': 'unt',
    'margarine': 'margarină',
    'vegetable oil': 'ulei vegetal',
    'coconut oil': 'ulei de cocos',
    'sugar': 'zahăr',
    'honey': 'miere',
    'brown sugar': 'zahăr brun',
    'milk': 'lapte',
    'almond milk': 'lapte de migdale',
    'soy milk': 'lapte de soia',
    'oat milk': 'lapte de ovăz',
  };
}
