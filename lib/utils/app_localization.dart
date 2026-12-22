import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'my_memory_translation.dart';

const String englishLocale = 'en';
const String romanianLocale = 'ro';
const List<String> supportedLocales = <String>[englishLocale, romanianLocale];

/// Traduce un text englezesc destinat utilizatorului în limba activă.
///
/// Șirurile sursă în engleză sunt folosite ca chei, pentru ca interfața implicită
/// să rămână neschimbată.
/// Suprascrierile în română se află în [AppLocalization._romanianMessages]. Marker-ii
/// de poziție au forma {name} și sunt înlocuiți cu valorile din [arguments].
String tr(String english, [Map<String, Object?> arguments = const <String, Object?>{}]) {
  return AppLocalization.translate(english, arguments);
}

/// Traduce conținutul adăugat de utilizator, păstrând textul sursă salvat.
String trCustomContent(String text) {
  if (AppLocalization.hasDictionaryEntry(text)) {
    return AppLocalization.translateDictionary(text);
  }
  return MyMemoryTranslation.translate(text, AppLocalization.locale);
}

/// Localizează o cantitate pentru afișare, fără a-i modifica valoarea salvată.
///
/// Cantitățile complete cunoscute și jetoanele de unitate folosesc dicționarul
/// sincron. Cantitățile personalizate necunoscute folosesc o singură cerere
/// simplă de traducere.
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

/// Gestionează preferința de limbă persistată și căutarea de traduceri din CookLogic.
class AppLocalization {
  static const String _storageKey = 'cooklogic_language';

  static String _locale = englishLocale;

  /// Notifică ascultătorii când se schimbă limba activă.
  static final ValueNotifier<String> localeNotifier = ValueNotifier<String>(englishLocale);

  static String get locale => _locale;

  /// Întoarce o traducere din dicționar, fără a porni o cerere în fundal.
  static String translateDictionary(String english) {
    return _locale == romanianLocale ? _romanianMessages[english] ?? english : english;
  }

  /// Indică dacă șirul sursă exact are o intrare sincronă în dicționar.
  static bool hasDictionaryEntry(String english) {
    return _romanianMessages.containsKey(english);
  }

  /// Încarcă limba salvată, revenind la engleză pentru valori lipsă sau invalide.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_storageKey);
    _setLocale(
      supportedLocales.contains(savedLocale) ? savedLocale! : englishLocale,
    );
  }

  /// Schimbă limba activă și salvează alegerea pe dispozitiv.
  static Future<void> setLocale(String locale) async {
    if (!supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported language');
    }

    _setLocale(locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, locale);
  }

  /// Setează limba activă și notifică ascultătorii, fără a persista alegerea.
  static void _setLocale(String locale) {
    if (_locale == locale) return;
    _locale = locale;
    localeNotifier.value = locale;
  }

  /// Întoarce traducerea din dicționar, cu revenire la șirul sursă.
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

  // Suprascrierile în română sunt indexate după șirul sursă englezesc exact. Dicționarul
  // acoperă textul interfeței integrate, plus catalogul integrat de rețete și
  // ingrediente (lib/data/sample_data.dart), realizările, cosmeticele, numele
  // rangurilor, titlurile de bucătar și etichetele de sezon (lib/utils/game_state.dart,
  // lib/theme/game_theme.dart).
  // Textul personalizat, contribuit de utilizator, folosește translatorul ușor de
  // sesiune și păstrează sursa salvată originală până la apariția unei traduceri.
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
    // --- Numele ingredientelor integrate (lib/data/sample_data.dart) ---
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

    // --- Categorii de ingrediente ---
    'condiments': 'Uleiuri și condimente',
    'dairy': 'Lactate',
    'fruits': 'Fructe',
    'grains': 'Cereale',
    'meat': 'Carne',
    'other': 'Altele',
    'spices': 'Condimente',
    'vegetables': 'Legume',

    // --- Categorii de rețete ---
    'breakfast': 'Mic dejun',
    'dessert': 'Desert',
    'dinner': 'Cină',
    'drinks': 'Băuturi',
    'lunch': 'Prânz',

    // --- Titluri de rețete ---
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

    // --- Descrieri de rețete ---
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

    // --- Instrucțiuni de rețete (șiruri complete) ---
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

    // --- Șiruri complexe de cantități (potrivire completă trQuantity) ---
    '1 can (400 g)': '1 conservă (400 g)',
    '1 can (226 g)': '1 conservă (226 g)',
    '1 piece (1.8 kg)': '1 bucată (1,8 kg)',
    '1/2 lemon': '1/2 lămâie',
    'to taste': 'după gust',

    // --- Jetoane de unitate pentru cantități (rezervă trQuantity + meniul derulant de unități) ---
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

    // --- Numele și descrierile realizărilor (lib/utils/game_state.dart) ---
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

    // --- Numele și descrierile cosmeticelor (lib/utils/game_state.dart) ---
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

    // --- Numele rangurilor (lib/theme/game_theme.dart) ---
    'Sunset Orange': 'Portocaliu apus',
    'Basil & Herb': 'Busuioc și ierburi',
    'Tomato Harvest': 'Recoltă de roșii',
    'Ceramic Tile': 'Placă ceramică',
    'Saffron Gold': 'Aur de șofran',

    // --- Titlurile de bucătar (lib/utils/game_state.dart) ---
    'Head Chef': 'Bucătar șef',
    'Sous Chef': 'Sous-chef',
    'Line Cook': 'Bucătar de linie',
    'Junior Cook': 'Bucătar junior',
    'Novice Chopper': 'Ucenic tocător',

    // --- Etichetele de sezon (lib/theme/game_theme.dart) ---
    'Fresh Spring': 'Primăvară proaspătă',
    'Summer Harvest': 'Recoltă de vară',
    'Autumn Harvest': 'Recoltă de toamnă',
    'Cozy Winter': 'Iarnă primititoare',

    // --- XP și termenii de substituție cu literă mică (recipe_detail_screen.dart) ---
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

    // --- Catalogul extins de ingrediente integrate ---
    'Greek Yogurt': 'Iaurt grecesc',
    'Parmesan': 'Parmezan',
    'Ricotta': 'Ricotta',
    'Cream Cheese': 'Cremă de brânză',
    'Broccoli': 'Broccoli',
    'Mushrooms': 'Ciuperci',
    'Eggplant': 'Vânătă',
    'Peas': 'Mazăre',
    'Corn': 'Porumb',
    'Cauliflower': 'Conopidă',
    'Celery': 'Țelină',
    'Pumpkin': 'Dovleac',
    'Asparagus': 'Sparanghel',
    'Avocado': 'Avocado',
    'Spring Onion': 'Ceapă verde',
    'Salmon': 'Somon',
    'Tuna': 'Ton',
    'Shrimp': 'Creveți',
    'Sausage': 'Cârnați',
    'Rolled Oats': 'Fulgi de ovăz',
    'Tortillas': 'Lipii tortilla',
    'Breadcrumbs': 'Pesmet',
    'Noodles': 'Tăiței',
    'Lasagna Sheets': 'Foi de lasagna',
    'Peanut Butter': 'Unt de arahide',
    'Mayonnaise': 'Maioneză',
    'Mustard': 'Muștar',
    'Tahini': 'Tahini',
    'Curry Paste': 'Pastă de curry',
    'Sesame Oil': 'Ulei de susan',
    'Vegetable Broth': 'Supă de legume',
    'Coconut Milk': 'Lapte de cocos',
    'Balsamic Vinegar': 'Oțet balsamic',
    'Salsa': 'Salsa',
    'Blueberries': 'Afine',
    'Strawberries': 'Căpșuni',
    'Pineapple': 'Ananas',
    'Peaches': 'Piersici',
    'Raisins': 'Stafide',
    'Cumin': 'Chimen',
    'Ginger': 'Ghimbir',
    'Parsley': 'Pătrunjel',
    'Dill': 'Mărar',
    'Mint': 'Mentă',
    'Vanilla Extract': 'Extract de vanilie',
    'Cocoa Powder': 'Pudră de cacao',
    'Chocolate Chips': 'Picături de ciocolată',
    'Chickpeas': 'Năut',
    'Black Beans': 'Fasole neagră',
    'Kidney Beans': 'Fasole roșie',
    'Lentils': 'Linte',
    'Tofu': 'Tofu',
    'Yeast': 'Drojdie',
    'Coconut Flakes': 'Fulgi de cocos',
    'Poppy Seeds': 'Semințe de mac',
    'Black Tea': 'Ceai negru',
    'Coffee': 'Cafea',
    'Coconut Oil': 'Ulei de cocos',
    'Almond Milk': 'Lapte de migdale',
    'Soy Milk': 'Lapte de soia',
    'Oat Milk': 'Lapte de ovăz',

    // --- Traducerile catalogului extins de rețete ---
    'Pepper and Tomato Shakshuka': 'Shakshuka cu ardei și roșii',
    'Eggs gently set in a warmly spiced tomato and pepper sauce.':
        'Ouă gătite ușor într-un sos de roșii și ardei cu mirodenii.',
    '1. Soften onion and pepper in olive oil, then stir in garlic and spices. 2. Add chopped tomatoes and simmer until thick. 3. Make wells, add eggs, cover, and cook until the whites are set.': '1. Înmoaie ceapa și ardeiul în ulei de măsline, apoi adaugă usturoiul și condimentele. 2. Pune roșiile tocate și fierbe până când sosul se îngroașă. 3. Fă adâncituri, adaugă ouăle, acoperă și gătește până se încheagă albușurile.',
    'Black Bean Breakfast Burrito': 'Burrito de mic dejun cu fasole neagră',
    'Soft scrambled eggs, beans, cheese, and salsa wrapped for an easy breakfast.':
        'Ouă moi, fasole, brânză și salsa, învelite într-o lipie pentru un mic dejun rapid.',
    '1. Warm the beans and tortillas. 2. Scramble the eggs in olive oil and fold in diced tomato. 3. Fill each tortilla with eggs, beans, cheese, and salsa, then roll snugly.': '1. Încălzește fasolea și lipiile. 2. Gătește ouăle jumări în ulei de măsline și adaugă roșia tăiată cubulețe. 3. Umple fiecare lipie cu ouă, fasole, brânză și salsa, apoi rulează strâns.',
    'Banana Cinnamon Overnight Oats': 'Ovăz cu banană și scorțișoară, lăsat peste noapte',
    'Creamy chilled oats sweetened with banana and a touch of honey.':
        'Fulgi de ovăz răciți și cremoși, îndulciți cu banană și puțină miere.',
    '1. Stir oats, milk, yogurt, honey, and cinnamon together in a jar. 2. Fold in half the sliced banana. 3. Cover and chill overnight; top with the remaining banana before serving.': '1. Amestecă într-un borcan ovăzul, laptele, iaurtul, mierea și scorțișoara. 2. Încorporează jumătate din banana feliată. 3. Acoperă și lasă la rece peste noapte; adaugă restul de banană înainte de servire.',
    'Baked Blueberry Oatmeal': 'Budincă de ovăz cu afine la cuptor',
    'A sliceable breakfast bake filled with blueberries and cinnamon.':
        'Un preparat de mic dejun cu afine și scorțișoară, ușor de porționat.',
    '1. Heat the oven to 180°C and grease a small baking dish with butter. 2. Mix oats, milk, egg, maple syrup, and cinnamon; fold in blueberries. 3. Bake 30 minutes until the center is set.': '1. Încălzește cuptorul la 180°C și unge cu unt o tavă mică. 2. Amestecă ovăzul, laptele, oul, siropul de arțar și scorțișoara, apoi încorporează afinele. 3. Coace 30 de minute, până se încheagă mijlocul.',
    'Spinach and Feta Egg Muffins': 'Brioșe cu ou, spanac și feta',
    'Portable baked egg cups with spinach and salty feta.':
        'Porții coapte de ou cu spanac și brânză feta sărată, ușor de luat la pachet.',
    '1. Heat the oven to 180°C and lightly oil a muffin tin. 2. Whisk eggs with milk and pepper, then stir in chopped spinach and crumbled feta. 3. Divide into the tin and bake 18 minutes until puffed and set.': '1. Încălzește cuptorul la 180°C și unge ușor o tavă de brioșe. 2. Bate ouăle cu laptele și piperul, apoi adaugă spanacul tocat și feta sfărâmată. 3. Împarte compoziția în forme și coace 18 minute, până crește și se încheagă.',
    'Blueberry Pancakes': 'Clătite americane cu afine',
    'Tender griddle pancakes dotted with fresh blueberries.': 'Clătite pufoase cu afine proaspete.',
    '1. Whisk flour, sugar, and baking powder; stir in egg and milk just until combined. 2. Fold in blueberries. 3. Cook small rounds on a buttered skillet, turning once bubbles appear.': '1. Amestecă făina, zahărul și praful de copt; adaugă oul și laptele și omogenizează. 2. Încorporează afinele. 3. Coace clătite mici într-o tigaie unsă cu unt și întoarce-le când apar bule.',
    'Banana Oat Porridge': 'Terci de ovăz cu banană',
    'Warm stovetop oats finished with banana, honey, and cinnamon.':
        'Ovăz cald, gătit pe aragaz și servit cu banană, miere și scorțișoară.',
    '1. Bring milk, oats, and salt to a gentle simmer. 2. Stir for 5 minutes until creamy. 3. Serve with sliced banana, honey, and cinnamon.': '1. Adu laptele, ovăzul și sarea la un clocot ușor. 2. Amestecă timp de 5 minute, până devine cremos. 3. Servește cu banană feliată, miere și scorțișoară.',
    'Broccoli and Pepper Frittata': 'Frittata cu broccoli și ardei',
    'A skillet-baked frittata with crisp vegetables and cheddar.':
        'Frittata coaptă în tigaie, cu legume și brânză cheddar.',
    '1. Heat the oven to 190°C; soften onion, pepper, and broccoli in an oven-safe skillet. 2. Pour in beaten eggs and sprinkle with cheddar. 3. Bake 12-15 minutes until the center is set.': '1. Încălzește cuptorul la 190°C; înmoaie ceapa, ardeiul și broccoli într-o tigaie potrivită pentru cuptor. 2. Toarnă ouăle bătute și presară cheddar. 3. Coace 12-15 minute, până se încheagă mijlocul.',
    'Cheddar Mushroom Omelette': 'Omletă cu ciuperci și cheddar',
    'A folded omelette filled with browned mushrooms and melted cheddar.':
        'Omletă împăturită, umplută cu ciuperci rumenite și cheddar topit.',
    '1. Brown sliced mushrooms in half the butter and set aside. 2. Pour beaten, seasoned eggs into the remaining butter and cook gently. 3. Add mushrooms and cheddar, fold, and serve when the cheese melts.': '1. Rumenește ciupercile feliate în jumătate din unt și pune-le deoparte. 2. Toarnă ouăle bătute și condimentate în untul rămas și gătește-le la foc mic. 3. Adaugă ciupercile și cheddarul, împăturește omleta și servește când brânza se topește.',
    'Greek Yogurt Berry Parfait': 'Parfait cu iaurt grecesc și fructe de pădure',
    'Layers of tangy yogurt, fruit, and oats make a quick no-cook breakfast.':
        'Straturi de iaurt acrișor, fructe și ovăz pentru un mic dejun rapid, fără gătire.',
    '1. Spoon half the yogurt into two glasses. 2. Add berries and oats, then layer with the remaining yogurt. 3. Drizzle with honey and serve chilled.': '1. Pune jumătate din iaurt în două pahare. 2. Adaugă fructele și ovăzul, apoi acoperă cu iaurtul rămas. 3. Stropește cu miere și servește rece.',
    'Golden Corn Fritters': 'Chifteluțe aurii de porumb',
    'Crisp-edged corn cakes with spring onion and a simple batter.':
        'Turtițe de porumb cu margini crocante și ceapă verde.',
    '1. Mix corn, flour, egg, sliced spring onion, and salt into a thick batter. 2. Heat olive oil in a skillet and drop in small spoonfuls. 3. Flatten lightly and cook until golden on both sides.': '1. Amestecă porumbul, făina, oul, ceapa verde feliată și sarea până obții un aluat gros. 2. Încinge uleiul de măsline într-o tigaie și pune linguri mici de aluat. 3. Aplatizează ușor și gătește până se rumenesc pe ambele părți.',
    'Apple Cinnamon Oatmeal': 'Terci de ovăz cu măr și scorțișoară',
    'Soft apples and cinnamon turn a bowl of oats into a cozy breakfast.':
        'Mărul fraged și scorțișoara transformă terciul de ovăz într-un mic dejun reconfortant.',
    '1. Cook diced apple in butter with cinnamon until just tender. 2. Add milk and oats; simmer, stirring, until creamy. 3. Sweeten with honey and serve warm.': '1. Gătește mărul tăiat cubulețe în unt cu scorțișoară până se înmoaie. 2. Adaugă laptele și ovăzul; fierbe amestecând până devine cremos. 3. Îndulcește cu miere și servește cald.',
    'Sausage and Potato Breakfast Hash': 'Amestec la tigaie cu cârnați și cartofi',
    'A hearty skillet of browned potatoes, sausage, peppers, and eggs.':
        'Un preparat consistent la tigaie cu cartofi rumeniți, cârnați, ardei și ouă.',
    '1. Brown sausage in a skillet, then add diced potato, onion, and pepper. 2. Season with paprika and cook covered until potatoes are tender. 3. Make two wells, add eggs, cover, and cook until set.': '1. Rumenește cârnații într-o tigaie, apoi adaugă cartofii, ceapa și ardeiul tăiate cubulețe. 2. Condimentează cu boia și gătește acoperit până se înmoaie cartofii. 3. Fă două adâncituri, adaugă ouăle, acoperă și gătește până se încheagă.',
    'Peanut Butter Banana Toast': 'Pâine prăjită cu unt de arahide și banană',
    'Toasted bread topped with creamy peanut butter and ripe banana.':
        'Pâine prăjită cu unt cremos de arahide și banană coaptă.',
    '1. Toast the bread until crisp. 2. Spread with peanut butter and arrange banana slices on top. 3. Finish with honey and a light sprinkle of cinnamon.': '1. Prăjește pâinea până devine crocantă. 2. Unge cu unt de arahide și așază deasupra felii de banană. 3. Adaugă miere și puțină scorțișoară.',
    'Ricotta and Honey Toast': 'Pâine prăjită cu ricotta și miere',
    'Creamy ricotta and fresh strawberries on warm toasted bread.':
        'Ricotta cremoasă și căpșuni proaspete pe pâine caldă, prăjită.',
    '1. Toast the bread and spread each slice with ricotta. 2. Top with sliced strawberries and a little lemon zest. 3. Drizzle with honey just before serving.': '1. Prăjește pâinea și unge fiecare felie cu ricotta. 2. Adaugă căpșunile feliate și puțină coajă de lămâie. 3. Stropește cu miere chiar înainte de servire.',
    'Carrot Oat Breakfast Muffins': 'Brioșe de mic dejun cu morcov și ovăz',
    'Soft muffins with grated carrot, oats, and warm cinnamon.':
        'Brioșe moi cu morcov ras, ovăz și scorțișoară aromată.',
    '1. Heat the oven to 180°C and line a muffin tin. 2. Combine flour, oats, sugar, baking powder, and cinnamon; stir in egg, milk, and grated carrot. 3. Divide into cups and bake 20 minutes.': '1. Încălzește cuptorul la 180°C și tapetează o tavă de brioșe. 2. Amestecă făina, ovăzul, zahărul, praful de copt și scorțișoara; încorporează oul, laptele și morcovul ras. 3. Împarte în forme și coace 20 de minute.',
    'Spinach and Egg Breakfast Quesadilla': 'Quesadilla de mic dejun cu spanac și ou',
    'Crisp tortillas enclose scrambled eggs, spinach, and melted cheese.':
        'Lipii crocante cu ouă jumări, spanac și brânză topită.',
    '1. Wilt spinach in olive oil, add beaten eggs, and scramble until just set. 2. Spoon the mixture and cheddar over one half of each tortilla. 3. Fold and toast in a skillet until crisp; serve with salsa.': '1. Înmoaie spanacul în ulei de măsline, adaugă ouăle bătute și gătește până se încheagă. 2. Pune amestecul și cheddarul pe jumătate din fiecare lipie. 3. Împăturește și rumenește într-o tigaie până devine crocantă; servește cu salsa.',
    'Lemon Poppy Seed Pancakes': 'Clătite cu lămâie și semințe de mac',
    'Bright lemon pancakes with a gentle crunch from poppy seeds.':
        'Clătite aromate cu lămâie și semințe de mac crocante.',
    '1. Mix flour, sugar, baking powder, and poppy seeds. 2. Whisk in egg, milk, lemon zest, and juice. 3. Cook spoonfuls in a buttered skillet, flipping when bubbles form.': '1. Amestecă făina, zahărul, praful de copt și semințele de mac. 2. Încorporează oul, laptele, coaja și sucul de lămâie. 3. Coace porții de aluat într-o tigaie unsă cu unt și întoarce-le când apar bule.',
    'Strawberry Banana Smoothie Bowl': 'Bol smoothie cu căpșuni și banană',
    'A thick fruit and yogurt bowl finished with crunchy oats.':
        'Un bol gros cu fructe și iaurt, completat cu ovăz crocant.',
    '1. Blend strawberries, banana, yogurt, milk, and honey until thick and smooth. 2. Pour into bowls. 3. Sprinkle oats over the top and serve immediately.': '1. Mixează căpșunile, banana, iaurtul, laptele și mierea până obții o compoziție groasă și fină. 2. Toarnă în boluri. 3. Presară ovăz deasupra și servește imediat.',
    'Baked Eggs with Spinach and Parmesan': 'Ouă la cuptor cu spanac și parmezan',
    'Individual eggs bake over garlicky spinach with a Parmesan topping.':
        'Ouă coapte individual peste spanac cu usturoi și parmezan.',
    '1. Heat the oven to 190°C and wilt spinach with garlic in olive oil. 2. Divide spinach among small baking dishes, add cream, and crack an egg into each. 3. Sprinkle with Parmesan and bake until whites are set.': '1. Încălzește cuptorul la 190°C și înmoaie spanacul cu usturoi în ulei de măsline. 2. Împarte spanacul în vase mici, adaugă smântână și sparge câte un ou în fiecare. 3. Presară parmezan și coace până se încheagă albușurile.',
    'Carrot and Lentil Soup': 'Supă de morcovi și linte',
    'Red lentils and carrots simmer into a filling, gently spiced soup.':
        'Lintea roșie și morcovii fierb într-o supă sățioasă, ușor condimentată.',
    '1. Soften onion and carrot in olive oil; stir in garlic and cumin. 2. Add lentils and broth, then simmer until the lentils are tender. 3. Blend until smooth or leave slightly chunky.': '1. Înmoaie ceapa și morcovul în ulei de măsline; adaugă usturoiul și chimenul. 2. Pune lintea și supa, apoi fierbe până se frăgezește lintea. 3. Pasează până devine fină sau lasă câteva bucăți.',
    'Tomato Basil Bruschetta': 'Bruschete cu roșii și busuioc',
    'Toasted bread carries a fresh tomato, basil, and balsamic topping.':
        'Pâine prăjită cu topping proaspăt de roșii, busuioc și oțet balsamic.',
    '1. Dice tomatoes and toss with chopped basil, balsamic vinegar, olive oil, and salt. 2. Toast bread slices until crisp and rub lightly with garlic. 3. Spoon the tomato mixture over the toast.': '1. Taie roșiile cubulețe și amestecă-le cu busuioc tocat, oțet balsamic, ulei de măsline și sare. 2. Prăjește feliile de pâine până devin crocante și freacă-le ușor cu usturoi. 3. Pune amestecul de roșii peste pâine.',
    'Chickpea Cucumber Salad': 'Salată de năut și castraveți',
    'Chickpeas, crisp cucumber, and feta meet a lemon-herb dressing.':
        'Năut, castravete crocant și feta cu dressing de lămâie și ierburi.',
    '1. Rinse and drain chickpeas, then combine with chopped cucumber and tomato. 2. Whisk lemon juice with olive oil and chopped parsley. 3. Toss with the dressing and crumble feta over the salad.': '1. Clătește și scurge năutul, apoi amestecă-l cu castravetele și roșia tocate. 2. Bate sucul de lămâie cu uleiul de măsline și pătrunjelul tocat. 3. Amestecă salata cu dressingul și sfărâmă feta deasupra.',
    'Tuna and Pea Pasta Salad': 'Salată de paste cu ton și mazăre',
    'A chilled pasta salad with tuna, peas, and a creamy mustard dressing.':
        'Salată rece de paste cu ton, mazăre și dressing cremos cu muștar.',
    '1. Cook pasta; add peas for the final 2 minutes, then drain and cool. 2. Mix mayonnaise, mustard, lemon juice, and pepper. 3. Fold the dressing and drained tuna through the pasta and chill.': '1. Fierbe pastele; adaugă mazărea în ultimele 2 minute, apoi scurge și răcește. 2. Amestecă maioneza, muștarul, sucul de lămâie și piperul. 3. Încorporează dressingul și tonul scurs în paste și răcește salata.',
    'Broccoli Cheddar Soup': 'Supă de broccoli și cheddar',
    'Tender broccoli and sharp cheddar make a comforting, creamy bowl.':
        'Broccoli fraged și cheddar aromat într-o supă cremoasă și reconfortantă.',
    '1. Soften chopped onion in butter, stir in flour, then slowly whisk in milk and broth. 2. Add broccoli and simmer until tender. 3. Stir in cheddar over low heat until melted.': '1. Înmoaie ceapa tocată în unt, adaugă făina, apoi încorporează treptat laptele și supa. 2. Pune broccoli și fierbe până se frăgezește. 3. Adaugă cheddarul la foc mic și amestecă până se topește.',
    'Black Bean and Corn Quesadillas': 'Quesadilla cu fasole neagră și porumb',
    'Crisp tortillas are filled with black beans, sweet corn, and cheese.':
        'Lipii crocante umplute cu fasole neagră, porumb dulce și brânză.',
    '1. Mix drained beans and corn with half the salsa. 2. Spread the filling and cheddar over half of each tortilla, then fold. 3. Toast in a lightly oiled skillet until crisp and the cheese melts; serve with remaining salsa.': '1. Amestecă fasolea scursă și porumbul cu jumătate din salsa. 2. Pune umplutura și cheddarul pe jumătate din fiecare lipie, apoi împăturește. 3. Rumenește într-o tigaie unsă ușor până devine crocantă și se topește brânza; servește cu salsa rămasă.',
    'Roasted Vegetable and Hummus Wraps': 'Lipii cu legume coapte și hummus',
    'Warm roasted vegetables and creamy tahini-hummus fill soft wraps.':
        'Legume coapte calde și hummus cremos cu tahini, în lipii moi.',
    '1. Roast chopped zucchini, pepper, and onion with olive oil at 210°C until browned. 2. Mash chickpeas with tahini and a spoonful of water. 3. Spread the mash on warm tortillas, add vegetables, and roll.': '1. Coace dovlecelul, ardeiul și ceapa tocate cu ulei de măsline la 210°C până se rumenesc. 2. Pasează năutul cu tahini și o lingură de apă. 3. Întinde pasta pe lipii calde, adaugă legumele și rulează.',
    'Mushroom and Mozzarella Melt': 'Sandviș cald cu ciuperci și mozzarella',
    'Garlicky mushrooms and stretchy mozzarella make a savory toasted sandwich.':
        'Ciupercile cu usturoi și mozzarella topită dau savoare unui sandviș prăjit.',
    '1. Cook sliced mushrooms with garlic and thyme until their moisture evaporates. 2. Layer mushrooms and mozzarella between bread slices and butter the outsides. 3. Toast in a skillet until golden and melted.': '1. Gătește ciupercile feliate cu usturoi și cimbru până se evaporă lichidul. 2. Pune ciupercile și mozzarella între feliile de pâine și unge exteriorul cu unt. 3. Prăjește în tigaie până se rumenește pâinea și se topește brânza.',
    'Salmon and Spinach Salad': 'Salată cu somon și spanac',
    'Flaked salmon, spinach, and orange make a bright lunch salad.':
        'Somon desfăcut în bucăți, spanac și portocală într-o salată proaspătă.',
    '1. Bake salmon at 200°C until it flakes easily, then cool slightly. 2. Arrange spinach and orange segments on plates. 3. Whisk lemon juice, olive oil, dill, and salt; dress the salad and top with salmon.': '1. Coace somonul la 200°C până se desface ușor, apoi lasă-l puțin să se răcească. 2. Așază spanacul și feliile de portocală pe farfurii. 3. Bate sucul de lămâie cu uleiul de măsline, mărarul și sarea; asezonează salata și adaugă somonul.',
    'Dill Egg Salad Sandwiches': 'Sandvișuri cu salată de ou și mărar',
    'Chopped eggs and fresh dill are folded into a tangy sandwich filling.':
        'Ouă tocate și mărar proaspăt într-o umplutură aromată pentru sandviș.',
    '1. Boil eggs until firm, cool, peel, and chop. 2. Stir with mayonnaise, mustard, and chopped dill. 3. Spoon onto bread with lettuce and close the sandwiches.': '1. Fierbe ouăle până se întăresc, răcește-le, curăță-le și toacă-le. 2. Amestecă-le cu maioneză, muștar și mărar tocat. 3. Pune compoziția pe pâine cu salată verde și închide sandvișurile.',
    'Greek Yogurt Chicken Salad': 'Salată de pui cu iaurt grecesc',
    'A light, creamy chicken salad with celery, apple, and herbs.':
        'Salată cremoasă și ușoară de pui cu țelină, măr și verdeață.',
    '1. Cook chicken until fully done, cool, and dice. 2. Mix yogurt with lemon juice, chopped parsley, and pepper. 3. Fold in chicken, diced celery, and apple; serve chilled.': '1. Gătește puiul complet, lasă-l să se răcească și taie-l cubulețe. 2. Amestecă iaurtul cu sucul de lămâie, pătrunjelul tocat și piperul. 3. Încorporează puiul, țelina și mărul cubulețe; servește rece.',
    'Corn and Potato Chowder': 'Supă cremoasă de porumb și cartofi',
    'Sweet corn and tender potatoes simmer in a creamy herb broth.':
        'Porumb dulce și cartofi fragezi fierți într-o supă cremoasă cu ierburi.',
    '1. Soften onion and celery in a pot, then add diced potato, corn, broth, and thyme. 2. Simmer until the potatoes are tender. 3. Stir in milk and warm gently before serving.': '1. Înmoaie ceapa și țelina într-o oală, apoi adaugă cartofii cubulețe, porumbul, supa și cimbrul. 2. Fierbe până se înmoaie cartofii. 3. Încorporează laptele și încălzește ușor înainte de servire.',
    'Ginger Tofu Lettuce Cups': 'Foi de salată umplute cu tofu și ghimbir',
    'Crisp lettuce cups hold savory tofu with ginger and sesame.':
        'Frunze crocante de salată umplute cu tofu aromat cu ghimbir și susan.',
    '1. Crumble tofu and brown it in sesame oil. 2. Add ginger, garlic, and soy sauce; cook until fragrant and lightly glazed. 3. Spoon into lettuce leaves and finish with sliced spring onion.': '1. Sfărâmă tofu și rumenește-l în ulei de susan. 2. Adaugă ghimbir, usturoi și sos de soia; gătește până devine aromat și ușor glazurat. 3. Pune în frunze de salată și adaugă ceapă verde feliată.',
    'Spinach Ricotta Pasta': 'Paste cu spanac și ricotta',
    'A quick pasta toss with wilted spinach and creamy ricotta.':
        'Paste rapide cu spanac înmuiat și ricotta cremoasă.',
    '1. Boil pasta until tender and reserve a cup of the cooking water. 2. Warm garlic in olive oil, add spinach, and stir until wilted. 3. Toss with pasta, ricotta, Parmesan, and enough cooking water to coat.': '1. Fierbe pastele până se înmoaie și păstrează o cană din apa de fierbere. 2. Încălzește usturoiul în ulei de măsline, adaugă spanacul și amestecă până se înmoaie. 3. Amestecă pastele cu ricotta, parmezan și suficientă apă de fierbere cât să le acopere.',
    'Avocado Chickpea Sandwich': 'Sandviș cu avocado și năut',
    'Mashed chickpeas and avocado make a satisfying lemony sandwich filling.':
        'Năutul și avocado pasate formează o umplutură sățioasă, cu lămâie.',
    '1. Mash chickpeas and avocado together with lemon juice and salt. 2. Stir in sliced spring onion. 3. Spread onto bread and add lettuce before closing the sandwiches.': '1. Pasează năutul și avocado cu suc de lămâie și sare. 2. Încorporează ceapa verde feliată. 3. Întinde pe pâine, adaugă salata și închide sandvișurile.',
    'Caprese Pasta Salad': 'Salată de paste caprese',
    'Pasta, tomato, mozzarella, and basil are tossed in olive oil.':
        'Paste, roșii, mozzarella și busuioc amestecate cu ulei de măsline.',
    '1. Cook pasta, drain, and cool under a light rinse. 2. Add chopped tomato, mozzarella, and basil. 3. Toss with olive oil, balsamic vinegar, and salt; chill briefly.': '1. Fierbe pastele, scurge-le și răcește-le cu puțină apă. 2. Adaugă roșia tocată, mozzarella și busuiocul. 3. Amestecă cu ulei de măsline, oțet balsamic și sare; răcește puțin.',
    'Pumpkin and Apple Soup': 'Supă de dovleac și mere',
    'Roasted pumpkin and apple blend into a naturally sweet autumn soup.':
        'Dovleacul copt și mărul se combină într-o supă de toamnă, natural dulce.',
    '1. Roast pumpkin, apple, and onion with olive oil at 200°C until tender. 2. Blend with warm broth and cinnamon until smooth. 3. Stir in cream and heat gently.': '1. Coace dovleacul, mărul și ceapa cu ulei de măsline la 200°C până se înmoaie. 2. Pasează cu supa caldă și scorțișoara până devine fină. 3. Încorporează smântâna și încălzește ușor.',
    'Roasted Cauliflower Quinoa Bowl': 'Bol cu quinoa și conopidă coaptă',
    'Spiced cauliflower and fluffy quinoa are finished with lemon tahini.':
        'Conopidă condimentată și quinoa pufoasă, completate cu tahini și lămâie.',
    '1. Roast cauliflower and chickpeas with olive oil and cumin at 210°C until browned. 2. Cook quinoa until fluffy. 3. Whisk tahini with lemon juice and water; serve over the grains and vegetables.': '1. Coace conopida și năutul cu ulei de măsline și chimen la 210°C până se rumenesc. 2. Fierbe quinoa până devine pufoasă. 3. Amestecă tahini cu suc de lămâie și apă; servește peste cereale și legume.',
    'Spring Vegetable Pasta': 'Paste cu legume de primăvară',
    'Pasta is tossed with asparagus, peas, lemon, and Parmesan.':
        'Paste amestecate cu sparanghel, mazăre, lămâie și parmezan.',
    '1. Cook pasta; add asparagus and peas for the final 3 minutes, then drain. 2. Warm garlic in olive oil and stir in lemon zest and juice. 3. Toss with pasta and Parmesan.': '1. Fierbe pastele; adaugă sparanghelul și mazărea în ultimele 3 minute, apoi scurge. 2. Încălzește usturoiul în ulei de măsline și adaugă coaja și sucul de lămâie. 3. Amestecă totul cu pastele și parmezanul.',
    'Tuna Melt Tortilla Wraps': 'Lipii rumenite cu ton și brânză',
    'A tuna and cheddar filling is toasted inside folded tortillas.':
        'Umplutură de ton și cheddar, rumenită în lipii împăturite.',
    '1. Mix drained tuna with mayonnaise and mustard. 2. Spread over tortillas, add sliced tomato and cheddar, then fold. 3. Toast in a dry skillet until the outside is crisp and the cheese melts.': '1. Amestecă tonul scurs cu maioneză și muștar. 2. Întinde pe lipii, adaugă roșia feliată și cheddarul, apoi împăturește. 3. Rumenește într-o tigaie uscată până devin crocante și se topește brânza.',
    'Lemon Garlic Salmon': 'Somon cu lămâie și usturoi',
    'Oven-baked salmon with lemon, garlic, and a light herb butter.':
        'Somon la cuptor cu lămâie, usturoi și unt aromat cu ierburi.',
    '1. Heat the oven to 200°C and place salmon on a lined tray. 2. Mix melted butter with lemon juice, garlic, parsley, salt, and pepper; brush over the fish. 3. Bake until the salmon flakes easily.': '1. Încălzește cuptorul la 200°C și așază somonul într-o tavă tapetată. 2. Amestecă untul topit cu suc de lămâie, usturoi, pătrunjel, sare și piper; unge peștele. 3. Coace până când somonul se desface ușor.',
    'Garlic Shrimp Tomato Pasta': 'Paste cu creveți, roșii și usturoi',
    'Juicy shrimp and tomatoes make a quick sauce for pasta.':
        'Creveți suculenți și roșii pentru un sos rapid de paste.',
    '1. Cook pasta until tender and reserve a little cooking water. 2. Sauté garlic in olive oil, add shrimp, and cook until opaque; stir in chopped tomatoes. 3. Toss with pasta, basil, and a splash of cooking water.': '1. Fierbe pastele până se înmoaie și păstrează puțină apă de fierbere. 2. Călește usturoiul în ulei de măsline, adaugă creveții și gătește până devin opaci; încorporează roșiile tocate. 3. Amestecă cu pastele, busuiocul și puțină apă de fierbere.',
    'Chicken and Pepper Fajitas': 'Fajitas cu pui și ardei',
    'Seasoned chicken strips and peppers are served in warm tortillas.':
        'Fâșii de pui condimentate și ardei, servite în lipii calde.',
    '1. Toss sliced chicken and vegetables with cumin, paprika, and olive oil. 2. Sear in a hot skillet, stirring until the chicken is fully cooked and vegetables soften. 3. Serve in warm tortillas.': '1. Amestecă puiul și legumele feliate cu chimen, boia și ulei de măsline. 2. Rumenește într-o tigaie încinsă, amestecând până când puiul este gătit complet și legumele se înmoaie. 3. Servește în lipii calde.',
    'Ginger Tofu Noodle Stir-Fry': 'Tăiței cu tofu și ghimbir, trași la tigaie',
    'Tofu, broccoli, and noodles are tossed in a savory ginger sauce.':
        'Tofu, broccoli și tăiței amestecați într-un sos aromat cu ghimbir.',
    '1. Cook noodles and drain. 2. Brown tofu in sesame oil, then add broccoli, carrot, and ginger; stir-fry until crisp-tender. 3. Add soy sauce and noodles, toss well, and heat through.': '1. Fierbe tăițeii și scurge-i. 2. Rumenește tofu în ulei de susan, apoi adaugă broccoli, morcovul și ghimbirul; gătește până rămân ușor crocante. 3. Pune sosul de soia și tăițeii, amestecă bine și încălzește.',
    'Lentil Shepherd’s Pie': 'Plăcintă cu linte și piure de cartofi',
    'A savory lentil and vegetable filling sits under creamy mashed potato.':
        'Umplutură sărată de linte și legume sub un strat cremos de piure.',
    '1. Simmer lentils with diced carrot, onion, and broth until tender. 2. Boil potatoes, then mash with butter and warm milk. 3. Spoon lentils into a baking dish, cover with mash, and bake at 200°C until lightly browned.': '1. Fierbe lintea cu morcovul și ceapa cubulețe în supă până se înmoaie. 2. Fierbe cartofii, apoi pasează-i cu unt și lapte cald. 3. Pune lintea într-un vas de cuptor, acoperă cu piure și coace la 200°C până se rumenește ușor.',
    'Coconut Chickpea Curry': 'Curry de năut cu lapte de cocos',
    'Chickpeas simmer with curry paste and coconut milk for a quick supper.':
        'Năut fiert cu pastă de curry și lapte de cocos pentru o cină rapidă.',
    '1. Cook rice according to its package directions. 2. Soften onion and garlic, stir in curry paste, then add chopped tomato and drained chickpeas. 3. Pour in coconut milk and simmer until thick; serve over rice.': '1. Fierbe orezul conform instrucțiunilor de pe ambalaj. 2. Înmoaie ceapa și usturoiul, adaugă pasta de curry, apoi roșia tocată și năutul scurs. 3. Toarnă laptele de cocos și fierbe până se îngroașă; servește peste orez.',
    'Parmesan Mushroom Risotto': 'Risotto cu ciuperci și parmezan',
    'Creamy rice is slowly cooked with mushrooms and finished with Parmesan.':
        'Orez cremos gătit încet cu ciuperci și completat cu parmezan.',
    '1. Warm broth in a saucepan. Brown mushrooms with half the butter and set aside. 2. Soften onion and garlic in the remaining butter, stir in rice, then add broth a ladle at a time while stirring. 3. When creamy and tender, fold in mushrooms and Parmesan.': '1. Încălzește supa într-o cratiță. Rumenește ciupercile în jumătate din unt și pune-le deoparte. 2. Înmoaie ceapa și usturoiul în untul rămas, adaugă orezul, apoi toarnă supa treptat, câte un polonic, amestecând. 3. Când orezul devine cremos și fraged, încorporează ciupercile și parmezanul.',
    'Baked Eggplant Parmesan': 'Vinete la cuptor cu parmezan',
    'Crisp eggplant slices bake under tomato sauce, mozzarella, and Parmesan.':
        'Felii crocante de vinete coapte sub sos de roșii, mozzarella și parmezan.',
    '1. Heat the oven to 200°C. Dip eggplant rounds in beaten egg, coat with breadcrumbs, and bake with olive oil until golden. 2. Layer with tomato sauce and cheeses in a baking dish. 3. Bake until bubbling and browned.': '1. Încălzește cuptorul la 200°C. Treci rondelele de vinete prin ou bătut și pesmet, apoi coace-le cu ulei de măsline până se rumenesc. 2. Așază-le în straturi cu sos de roșii și brânzeturi într-un vas de cuptor. 3. Coace până când preparatul bolborosește și se rumenește.',
    'Spinach and Ricotta Lasagna': 'Lasagna cu spanac și ricotta',
    'Layers of pasta, spinach ricotta, and tomato sauce bake until golden.':
        'Straturi de paste, spanac cu ricotta și sos de roșii, coapte până se rumenesc.',
    '1. Wilt spinach, cool, and mix with ricotta and egg. 2. Layer tomato sauce, pasta sheets, spinach mixture, and mozzarella in a baking dish. 3. Top with Parmesan and bake at 190°C until tender and bubbling.': '1. Înmoaie spanacul, lasă-l să se răcească și amestecă-l cu ricotta și ou. 2. Așază în straturi sos de roșii, foi de lasagna, amestecul de spanac și mozzarella într-un vas de cuptor. 3. Presară parmezan și coace la 190°C până se frăgezește și bolborosește.',
    'Sausage, Pepper, and Potato Skillet': 'Tigaie cu cârnați, ardei și cartofi',
    'A one-pan supper of browned sausage, peppers, and tender potatoes.':
        'O cină într-o singură tigaie cu cârnați rumeniți, ardei și cartofi fragezi.',
    '1. Brown sliced sausage in a large skillet and set aside. 2. Add diced potatoes, pepper, and onion with olive oil; cover and cook until tender. 3. Return sausage, add garlic and paprika, and cook through.': '1. Rumenește cârnații feliați într-o tigaie mare și pune-i deoparte. 2. Adaugă cartofii cubulețe, ardeiul și ceapa cu ulei de măsline; acoperă și gătește până se înmoaie. 3. Pune cârnații înapoi, adaugă usturoi și boia și gătește până sunt gata.',
    'Pumpkin and Coconut Curry': 'Curry de dovleac cu lapte de cocos',
    'Pumpkin and chickpeas simmer in a mellow coconut curry sauce.':
        'Dovleac și năut fierte într-un sos blând de curry și cocos.',
    '1. Cook rice separately. 2. Soften onion, stir in curry paste, and add cubed pumpkin, chickpeas, and coconut milk. 3. Simmer until pumpkin is tender; fold in spinach and serve with rice.': '1. Fierbe orezul separat. 2. Înmoaie ceapa, adaugă pasta de curry, apoi dovleacul cubulețe, năutul și laptele de cocos. 3. Fierbe până se înmoaie dovleacul; încorporează spanacul și servește cu orez.',
    'Honey Mustard Chicken': 'Pui cu miere și muștar',
    'Chicken pieces roast under a tangy honey and mustard glaze.':
        'Bucăți de pui coapte sub o glazură acrișoară de miere și muștar.',
    '1. Heat the oven to 200°C. Whisk mustard, honey, lemon juice, garlic, olive oil, and thyme. 2. Coat chicken with the glaze and arrange in a baking dish. 3. Roast until the thickest pieces are fully cooked.': '1. Încălzește cuptorul la 200°C. Amestecă muștarul, mierea, sucul de lămâie, usturoiul, uleiul de măsline și cimbrul. 2. Acoperă puiul cu glazura și așază-l într-un vas de cuptor. 3. Coace până când bucățile cele mai groase sunt gătite complet.',
    'Turkey Meatballs in Tomato Sauce': 'Chifteluțe de curcan în sos de roșii',
    'Oven-browned turkey meatballs finish gently in a herby tomato sauce.':
        'Chifteluțe de curcan rumenite la cuptor, fierte ușor într-un sos de roșii cu ierburi.',
    '1. Mix turkey with egg, breadcrumbs, Parmesan, and half the oregano; shape into small balls. 2. Bake at 200°C until browned and fully cooked. 3. Simmer garlic and tomato sauce with remaining oregano, add meatballs, and heat through.': '1. Amestecă curcanul cu ou, pesmet, parmezan și jumătate din oregano; formează biluțe mici. 2. Coace la 200°C până se rumenesc și sunt gătite complet. 3. Fierbe sosul de roșii cu usturoiul și oregano rămas, adaugă chifteluțele și încălzește.',
    'Crispy Tuna Patties': 'Chifteluțe crocante de ton',
    'Golden pan-seared tuna cakes with lemon and a tender center.':
        'Chifteluțe de ton rumenite în tigaie, cu lămâie și mijloc fraged.',
    '1. Drain tuna and mix with egg, breadcrumbs, mayonnaise, lemon juice, and dill. 2. Shape into patties and chill briefly. 3. Pan-fry in olive oil until crisp and heated through.': '1. Scurge tonul și amestecă-l cu ou, pesmet, maioneză, suc de lămâie și mărar. 2. Formează chifteluțe plate și răcește-le puțin. 3. Prăjește-le în ulei de măsline până devin crocante și se încălzesc complet.',
    'Honey Soy Salmon Rice Bowls': 'Boluri cu somon, orez și glazură de miere cu soia',
    'Salmon is glazed with honey and soy and served over fluffy rice.':
        'Somon glazurat cu miere și sos de soia, servit peste orez pufos.',
    '1. Cook rice and slice the cucumber. 2. Stir soy sauce, honey, ginger, and garlic together; brush over salmon. 3. Bake at 200°C until the fish flakes easily, then serve over rice with cucumber.': '1. Fierbe orezul și feliază castravetele. 2. Amestecă sosul de soia, mierea, ghimbirul și usturoiul; unge somonul. 3. Coace la 200°C până când peștele se desface ușor, apoi servește peste orez cu castravete.',
    'Two-Bean Vegetable Chili': 'Chili de legume cu două feluri de fasole',
    'Black and kidney beans simmer with tomatoes, peppers, and cumin.':
        'Fasole neagră și roșie, fierte cu roșii, ardei și chimen.',
    '1. Soften onion and pepper in a heavy pot. 2. Add chopped tomato, drained beans, cumin, and chili powder. 3. Simmer until thick, stirring occasionally.': '1. Înmoaie ceapa și ardeiul într-o oală cu fund gros. 2. Adaugă roșia tocată, fasolea scursă, chimenul și pudra de chili. 3. Fierbe până se îngroașă, amestecând din când în când.',
    'Creamy Tomato Basil Pasta': 'Paste cremoase cu roșii și busuioc',
    'Tomato sauce, cream, and basil coat pasta for a simple weeknight meal.':
        'Sosul de roșii, smântâna și busuiocul îmbracă pastele pentru o cină simplă.',
    '1. Cook pasta until al dente and reserve a little cooking water. 2. Warm garlic in olive oil, add tomato sauce and cream, and simmer gently. 3. Toss with pasta, basil, Parmesan, and cooking water as needed.': '1. Fierbe pastele al dente și păstrează puțină apă de fierbere. 2. Încălzește usturoiul în ulei de măsline, adaugă sosul de roșii și smântâna și fierbe ușor. 3. Amestecă cu pastele, busuiocul, parmezanul și, dacă este nevoie, puțină apă de fierbere.',
    'Spinach Mushroom Quiche': 'Quiche cu spanac și ciuperci',
    'A flaky savory pie filled with spinach, mushrooms, and egg custard.':
        'Tartă sărată fragedă, umplută cu spanac, ciuperci și cremă de ou.',
    '1. Rub butter into flour with a little cold water, press into a tart tin, and chill. 2. Cook mushrooms and spinach, then spread over the crust. 3. Pour over beaten eggs and cream, add cheese, and bake at 190°C until set.': '1. Freacă untul cu făina și puțină apă rece, presează aluatul într-o formă de tartă și răcește. 2. Gătește ciupercile și spanacul, apoi întinde-le peste crustă. 3. Toarnă ouăle bătute cu smântână, adaugă brânza și coace la 190°C până se încheagă.',
    'Cauliflower and Pea Fried Rice': 'Orez prăjit cu conopidă și mazăre',
    'Finely chopped cauliflower makes a quick skillet base with peas and egg.':
        'Conopidă mărunțită, gătită rapid în tigaie cu mazăre și ou.',
    '1. Pulse cauliflower into small rice-like pieces and dice the carrot. 2. Scramble eggs in sesame oil, then stir-fry carrot, cauliflower, and peas until tender. 3. Add soy sauce and sliced spring onion; toss and serve hot.': '1. Mărunțește conopida în bucățele mici, asemănătoare orezului, și taie morcovul cubulețe. 2. Gătește ouăle jumări în ulei de susan, apoi adaugă morcovul, conopida și mazărea și gătește până se înmoaie. 3. Pune sosul de soia și ceapa verde feliată; amestecă și servește cald.',
    'Beef-Stuffed Eggplant': 'Vinete umplute cu carne de vită',
    'Roasted eggplant halves are filled with seasoned beef and tomato.':
        'Jumătăți de vinete coapte, umplute cu carne de vită condimentată și roșii.',
    '1. Halve eggplants, score the flesh, brush with oil, and roast at 200°C until soft. 2. Brown beef with onion and garlic; stir in chopped tomato. 3. Fill the eggplant halves, top with Parmesan, and bake until bubbling.': '1. Taie vinetele în jumătate, crestează pulpa, unge cu ulei și coace la 200°C până se înmoaie. 2. Rumenește carnea de vită cu ceapă și usturoi; adaugă roșia tocată. 3. Umple vinetele, presară parmezan și coace până bolborosește.',
    'Lentil Bolognese': 'Sos bolognese cu linte',
    'Lentils, carrots, and tomatoes form a hearty sauce for pasta.':
        'Lintea, morcovii și roșiile formează un sos consistent pentru paste.',
    '1. Simmer lentils in water until tender and drain. 2. Soften diced carrot and onion, add garlic, tomato sauce, oregano, and lentils. 3. Cook pasta and spoon the thick sauce over it.': '1. Fierbe lintea în apă până se înmoaie, apoi scurge-o. 2. Înmoaie morcovul și ceapa cubulețe, adaugă usturoiul, sosul de roșii, oregano și lintea. 3. Fierbe pastele și pune deasupra sosul gros.',
    'Cumin Shrimp Tacos': 'Tacos cu creveți și chimen',
    'Warm tortillas hold spiced shrimp, crunchy cabbage, and cool yogurt.':
        'Lipii calde cu creveți condimentați, varză crocantă și iaurt răcoritor.',
    '1. Toss shrimp with cumin and olive oil; cook in a hot pan until opaque. 2. Mix shredded cabbage with lime juice. 3. Fill warm tortillas with shrimp and cabbage, then add a spoon of sour cream.': '1. Amestecă creveții cu chimen și ulei de măsline; gătește-i într-o tigaie încinsă până devin opaci. 2. Amestecă varza tăiată fin cu suc de lime. 3. Umple lipiile calde cu creveți și varză, apoi adaugă o lingură de smântână.',
    'Pork and Pineapple Stir-Fry': 'Porc cu ananas, tras la tigaie',
    'Tender pork and pineapple cook quickly with peppers and ginger.':
        'Carnea fragedă de porc și ananasul se gătesc rapid cu ardei și ghimbir.',
    '1. Cook rice separately. 2. Sear thin pork strips in sesame oil until cooked through; add pepper and ginger. 3. Stir in pineapple and soy sauce, warm through, and serve over rice.': '1. Fierbe orezul separat. 2. Rumenește fâșiile subțiri de porc în ulei de susan până sunt gătite; adaugă ardeiul și ghimbirul. 3. Încorporează ananasul și sosul de soia, încălzește și servește peste orez.',
    'Peanut Chicken Noodles': 'Tăiței cu pui și sos de arahide',
    'Chicken and noodles are coated in a creamy peanut and soy dressing.':
        'Pui și tăiței acoperiți cu un dressing cremos de arahide și soia.',
    '1. Cook noodles and slice cooked chicken. 2. Whisk peanut butter with soy sauce, lime juice, garlic, and a little warm water. 3. Toss noodles and chicken with the sauce and sesame oil.': '1. Fierbe tăițeii și feliază puiul gătit. 2. Amestecă untul de arahide cu sos de soia, suc de lime, usturoi și puțină apă caldă. 3. Amestecă tăițeii și puiul cu sosul și uleiul de susan.',
    'Broccoli Cheddar Baked Potatoes': 'Cartofi copți cu broccoli și cheddar',
    'Fluffy baked potatoes are topped with broccoli and melted cheddar.':
        'Cartofi copți și pufoși, acoperiți cu broccoli și cheddar topit.',
    '1. Bake potatoes at 200°C until tender when pierced. 2. Steam broccoli until bright green and chop into small pieces. 3. Split potatoes, fluff with butter and milk, then top with broccoli and cheddar.': '1. Coace cartofii la 200°C până se înmoaie când îi înțepi. 2. Gătește broccoli la abur până devine verde intens și taie-l mărunt. 3. Crestează cartofii, afânează-i cu unt și lapte, apoi adaugă broccoli și cheddar.',
    'Roasted Vegetable Couscous': 'Couscous cu legume coapte',
    'Couscous is served with cumin-roasted vegetables and chickpeas.':
        'Couscous servit cu legume și năut coapte cu chimen.',
    '1. Roast diced sweet potato, zucchini, pepper, and drained chickpeas with oil and cumin at 210°C until browned. 2. Prepare couscous according to its package directions. 3. Fluff the couscous and serve with the roasted vegetables.': '1. Coace cartoful dulce, dovlecelul, ardeiul și năutul scurs, tăiate cubulețe, cu ulei și chimen la 210°C până se rumenesc. 2. Prepară couscousul conform instrucțiunilor de pe ambalaj. 3. Afânează couscousul și servește-l cu legumele coapte.',
    'Beef Lettuce Wraps': 'Frunze de salată umplute cu vită',
    'Savory ground beef is spooned into crisp lettuce with ginger and soy.':
        'Carne tocată de vită aromată, pusă în frunze crocante de salată cu ghimbir și soia.',
    '1. Brown beef in sesame oil, breaking it into small pieces. 2. Stir in ginger, garlic, and soy sauce; cook until fragrant. 3. Spoon into lettuce leaves and finish with sliced spring onion.': '1. Rumenește carnea de vită în ulei de susan, desfăcând-o în bucăți mici. 2. Adaugă ghimbir, usturoi și sos de soia; gătește până devine aromată. 3. Pune în frunze de salată și completează cu ceapă verde feliată.',
    'Salmon Avocado Rice Bowl': 'Bol cu somon, avocado și orez',
    'Baked salmon, avocado, and cucumber are arranged over warm rice.':
        'Somon copt, avocado și castravete așezate peste orez cald.',
    '1. Cook rice and bake salmon at 200°C until it flakes easily. 2. Slice avocado and cucumber. 3. Divide rice into bowls, add salmon and vegetables, and finish with soy sauce, lemon, and sesame oil.': '1. Fierbe orezul și coace somonul la 200°C până se desface ușor. 2. Feliază avocado și castravetele. 3. Împarte orezul în boluri, adaugă somon și legume, apoi completează cu sos de soia, lămâie și ulei de susan.',
    'Chicken Coconut Spinach Curry': 'Curry de pui cu cocos și spanac',
    'Chicken and spinach simmer in a fragrant coconut curry sauce.':
        'Pui și spanac fierte într-un sos aromat de curry și cocos.',
    '1. Cook rice separately. 2. Brown chicken with onion, stir in curry paste, and add coconut milk. 3. Simmer until chicken is fully cooked, fold in spinach, and finish with lime juice.': '1. Fierbe orezul separat. 2. Rumenește puiul cu ceapă, încorporează pasta de curry și adaugă laptele de cocos. 3. Fierbe până când puiul este gătit complet, adaugă spanacul și termină cu suc de lime.',
    'Black Bean and Corn Enchiladas': 'Enchiladas cu fasole neagră și porumb',
    'Bean-filled tortillas bake under tomato sauce and melted cheddar.':
        'Lipii umplute cu fasole, coapte sub sos de roșii și cheddar topit.',
    '1. Mix drained beans and corn with cumin and half the salsa. 2. Fill tortillas, roll, and arrange seam-side down in a baking dish; cover with tomato sauce. 3. Add cheddar and bake at 190°C until bubbling.': '1. Amestecă fasolea scursă și porumbul cu chimen și jumătate din salsa. 2. Umple lipiile, rulează-le și așază-le cu îmbinarea în jos într-un vas de cuptor; acoperă cu sos de roșii. 3. Adaugă cheddar și coace la 190°C până bolborosește.',
    'Blueberry Breakfast Muffins': 'Brioșe de mic dejun cu afine',
    'Soft, lightly sweet muffins burst with blueberries.':
        'Brioșe moi, ușor dulci, pline cu afine.',
    '1. Heat the oven to 190°C and prepare a muffin tin. 2. Mix flour, sugar, and baking powder; stir in egg, milk, and melted butter. 3. Fold in blueberries, divide into cups, and bake until golden.': '1. Încălzește cuptorul la 190°C și pregătește o tavă de brioșe. 2. Amestecă făina, zahărul și praful de copt; adaugă oul, laptele și untul topit. 3. Încorporează afinele, împarte compoziția în forme și coace până se rumenesc.',
    'Oatmeal Raisin Cookies': 'Fursecuri cu ovăz și stafide',
    'Chewy oat cookies are flavored with cinnamon and plump raisins.':
        'Fursecuri moi cu ovăz, scorțișoară și stafide.',
    '1. Heat the oven to 180°C and cream softened butter with sugar. 2. Beat in egg, then stir in flour, oats, cinnamon, and raisins. 3. Drop spoonfuls onto a tray and bake until the edges are lightly browned.': '1. Încălzește cuptorul la 180°C și freacă untul moale cu zahărul. 2. Încorporează oul, apoi amestecă făina, ovăzul, scorțișoara și stafidele. 3. Pune grămăjoare pe tavă și coace până se rumenesc ușor marginile.',
    'Fudgy Cocoa Brownies': 'Negrese dense cu cacao',
    'Dense chocolate brownies use cocoa for a deep, rich flavor.':
        'Negrese dense cu cacao pentru o aromă intensă de ciocolată.',
    '1. Heat the oven to 175°C and line a small baking pan. 2. Stir melted butter, sugar, cocoa, eggs, and vanilla together; fold in flour and chocolate chips. 3. Bake until the edges are set and the center remains slightly soft.': '1. Încălzește cuptorul la 175°C și tapetează o tavă mică. 2. Amestecă untul topit, zahărul, cacaoa, ouăle și vanilia; încorporează făina și picăturile de ciocolată. 3. Coace până se încheagă marginile, iar mijlocul rămâne ușor moale.',
    'Lemon Yogurt Loaf Cake': 'Chec cu lămâie și iaurt',
    'A tender loaf cake gets its fresh flavor from lemon and yogurt.':
        'Un chec fraged, cu aromă proaspătă de lămâie și iaurt.',
    '1. Heat the oven to 175°C and grease a loaf pan. 2. Cream butter and sugar, beat in eggs, then stir in yogurt and lemon zest. 3. Fold in flour and baking powder; bake until a tester comes out clean.': '1. Încălzește cuptorul la 175°C și unge o formă de chec. 2. Freacă untul cu zahărul, adaugă ouăle, apoi iaurtul și coaja de lămâie. 3. Încorporează făina și praful de copt; coace până când o scobitoare iese curată.',
    'Strawberry Cream Shortcakes': 'Prăjiturele cu căpșuni și frișcă',
    'Buttery shortcakes are split and filled with strawberries and cream.':
        'Prăjiturele fragede cu unt, umplute cu căpșuni și frișcă.',
    '1. Mix flour, sugar, and baking powder; rub in cold butter and stir in milk. 2. Shape into rounds and bake at 200°C until golden. 3. Split cooled shortcakes and fill with sliced strawberries and whipped cream.': '1. Amestecă făina, zahărul și praful de copt; încorporează untul rece și laptele. 2. Formează discuri și coace la 200°C până se rumenesc. 3. Taie prăjiturelele răcite și umple-le cu căpșuni feliate și frișcă.',
    'Peach Oat Crumble': 'Crumble cu piersici și ovăz',
    'Juicy peaches bake under a crisp topping of oats and cinnamon.':
        'Piersici zemoase coapte sub un strat crocant de ovăz și scorțișoară.',
    '1. Slice peaches, toss with lemon juice, and place in a baking dish. 2. Rub butter into oats, flour, sugar, and cinnamon until crumbly. 3. Scatter over the fruit and bake at 190°C until bubbling.': '1. Feliază piersicile, amestecă-le cu suc de lămâie și pune-le într-un vas de cuptor. 2. Freacă untul cu ovăz, făină, zahăr și scorțișoară până obții firimituri. 3. Presară peste fructe și coace la 190°C până bolborosește.',
    'Cinnamon Pumpkin Muffins': 'Brioșe cu dovleac și scorțișoară',
    'Moist pumpkin muffins are warmly spiced and easy to share.':
        'Brioșe fragede cu dovleac și mirodenii aromate, ușor de împărțit.',
    '1. Heat the oven to 180°C and prepare a muffin tin. 2. Whisk mashed roasted pumpkin with sugar, eggs, and oil. 3. Fold in flour, baking powder, and cinnamon; bake until the centers spring back.': '1. Încălzește cuptorul la 180°C și pregătește o tavă de brioșe. 2. Bate dovleacul copt și pasat cu zahărul, ouăle și uleiul. 3. Încorporează făina, praful de copt și scorțișoara; coace până când mijlocul revine la apăsare.',
    'Carrot Cake Cupcakes': 'Brioșe cu morcov și cremă de brânză',
    'Spiced carrot cupcakes are topped with a tangy cream cheese finish.':
        'Brioșe condimentate cu morcov, acoperite cu cremă ușor acrișoară de brânză.',
    '1. Heat the oven to 180°C and line a cupcake tin. 2. Whisk sugar, eggs, and oil; fold in grated carrot, flour, and cinnamon. 3. Bake until set, cool completely, and spread with softened cream cheese.': '1. Încălzește cuptorul la 180°C și pregătește o tavă de brioșe. 2. Bate zahărul, ouăle și uleiul; încorporează morcovul ras, făina și scorțișoara. 3. Coace până se încheagă, răcește complet și unge cu cremă de brânză moale.',
    'Coconut Macaroons': 'Biluțe cu fulgi de cocos',
    'Chewy coconut mounds bake until their edges turn golden.':
        'Biluțe moi cu cocos, coapte până când marginile devin aurii.',
    '1. Heat the oven to 170°C and line a baking tray. 2. Stir coconut, sugar, eggs, vanilla, and salt until evenly combined. 3. Shape small mounds and bake until golden at the edges.': '1. Încălzește cuptorul la 170°C și tapetează o tavă. 2. Amestecă fulgii de cocos, zahărul, ouăle, vanilia și sarea. 3. Formează grămăjoare mici și coace până se rumenesc marginile.',
    'Chocolate Chip Banana Bread': 'Chec cu banane și picături de ciocolată',
    'Ripe bananas and chocolate chips make a rich twist on a loaf cake.':
        'Bananele coapte și ciocolata dau un gust bogat acestui chec.',
    '1. Heat the oven to 175°C and grease a loaf pan. 2. Mash bananas; stir in melted butter, sugar, and eggs. 3. Fold in flour, baking powder, and chocolate chips, then bake until a tester comes out clean.': '1. Încălzește cuptorul la 175°C și unge o formă de chec. 2. Pasează bananele; amestecă-le cu untul topit, zahărul și ouăle. 3. Încorporează făina, praful de copt și picăturile de ciocolată, apoi coace până când o scobitoare iese curată.',
    'Vanilla Cinnamon Rice Pudding': 'Orez cu lapte, vanilie și scorțișoară',
    'Slow-simmered rice becomes a softly sweet, creamy dessert.':
        'Orez fiert încet într-un desert cremos și ușor dulce.',
    '1. Combine rice, milk, sugar, and salt in a heavy saucepan. 2. Simmer gently, stirring often, until the rice is tender and the mixture thickens. 3. Stir in vanilla and cinnamon; serve warm or chilled.': '1. Pune orezul, laptele, zahărul și sarea într-o cratiță cu fund gros. 2. Fierbe la foc mic, amestecând des, până se înmoaie orezul și compoziția se îngroașă. 3. Adaugă vanilia și scorțișoara; servește cald sau rece.',
    'Peanut Butter Cookies': 'Fursecuri cu unt de arahide',
    'Soft-centered peanut butter cookies bake with lightly crisp edges.':
        'Fursecuri cu unt de arahide, moi la mijloc și ușor crocante pe margini.',
    '1. Heat the oven to 175°C and line a baking tray. 2. Cream peanut butter, butter, and sugar; beat in egg and vanilla, then stir in flour. 3. Shape into balls, flatten lightly, and bake until the edges are set.': '1. Încălzește cuptorul la 175°C și tapetează o tavă. 2. Freacă untul de arahide, untul și zahărul; adaugă oul și vanilia, apoi făina. 3. Formează bile, aplatizează-le ușor și coace până se întăresc marginile.',
    'Apple Oat Crumble Bars': 'Batoane crumble cu mere și ovăz',
    'Cinnamon apples are sandwiched between buttery oat layers.':
        'Mere cu scorțișoară între straturi fragede de ovăz și unt.',
    '1. Heat the oven to 180°C and line a square pan. 2. Mix oats, flour, sugar, and melted butter; press half into the pan. 3. Add sliced apples with cinnamon and lemon, cover with remaining crumbs, and bake until golden.': '1. Încălzește cuptorul la 180°C și tapetează o tavă pătrată. 2. Amestecă ovăzul, făina, zahărul și untul topit; presează jumătate în tavă. 3. Adaugă mere feliate cu scorțișoară și lămâie, acoperă cu firimiturile rămase și coace până se rumenesc.',
    'Simple Vanilla Cupcakes': 'Brioșe simple cu vanilie',
    'Light vanilla cupcakes are an easy base for a celebratory treat.':
        'Brioșe ușoare cu vanilie, potrivite pentru un desert festiv.',
    '1. Heat the oven to 180°C and line a cupcake tin. 2. Beat butter and sugar until fluffy, then add eggs and vanilla. 3. Fold in flour and baking powder with milk; bake until the tops spring back.': '1. Încălzește cuptorul la 180°C și pregătește o tavă de brioșe. 2. Bate untul și zahărul până devin pufoase, apoi adaugă ouăle și vanilia. 3. Încorporează făina și praful de copt împreună cu laptele; coace până când partea de sus revine la apăsare.',
    'Chocolate Chip Scones': 'Scones cu picături de ciocolată',
    'Tender buttery scones are studded with chocolate chips.':
        'Scones fragede cu unt și picături de ciocolată.',
    '1. Heat the oven to 200°C. Mix flour, sugar, and baking powder, then rub in cold butter. 2. Stir in milk, vanilla, and chocolate chips to form a soft dough. 3. Shape into wedges and bake until lightly browned.': '1. Încălzește cuptorul la 200°C. Amestecă făina, zahărul și praful de copt, apoi încorporează untul rece. 2. Adaugă laptele, vanilia și picăturile de ciocolată pentru a forma un aluat moale. 3. Taie triunghiuri și coace până se rumenesc ușor.',
    'Mixed Berry Oat Crumble': 'Crumble cu fructe de pădure și ovăz',
    'Blueberries and strawberries bubble beneath a crisp oat topping.':
        'Afine și căpșuni coapte sub un strat crocant de ovăz.',
    '1. Heat the oven to 190°C; toss berries with lemon juice and a spoon of sugar. 2. Rub butter into oats, flour, and remaining sugar until crumbly. 3. Scatter the topping over the fruit and bake until bubbling.': '1. Încălzește cuptorul la 190°C; amestecă fructele cu suc de lămâie și o lingură de zahăr. 2. Freacă untul cu ovăzul, făina și zahărul rămas până obții firimituri. 3. Presară toppingul peste fructe și coace până bolborosește.',
    'Soft Cinnamon Rolls': 'Rulouri pufoase cu scorțișoară',
    'A soft yeast dough spirals around a buttery cinnamon filling.':
        'Aluat moale cu drojdie, rulat în jurul unei umpluturi cu unt și scorțișoară.',
    '1. Mix warm milk, yeast, sugar, egg, and flour into a soft dough; knead until smooth and let rise until doubled. 2. Roll out, spread with butter, and sprinkle with cinnamon sugar. 3. Roll, slice, rise again, and bake at 180°C until golden.': '1. Amestecă laptele cald, drojdia, zahărul, oul și făina până obții un aluat moale; frământă până devine fin și lasă-l să crească până își dublează volumul. 2. Întinde aluatul, unge cu unt și presară zahăr cu scorțișoară. 3. Rulează, feliază, lasă să crească din nou și coace la 180°C până se rumenește.',
    'Bright Lemon Bars': 'Batoane cu lămâie',
    'A short buttery base supports a tangy baked lemon topping.':
        'Bază fragedă cu unt și un strat copt, acrișor, cu lămâie.',
    '1. Heat the oven to 175°C; mix flour, half the sugar, and butter, then press into a lined pan and bake briefly. 2. Whisk eggs with remaining sugar and lemon juice. 3. Pour over the base and bake until the topping is set; cool before slicing.': '1. Încălzește cuptorul la 175°C; amestecă făina, jumătate din zahăr și untul, presează într-o tavă tapetată și coace puțin. 2. Bate ouăle cu zahărul rămas și sucul de lămâie. 3. Toarnă peste bază și coace până se încheagă; răcește înainte de a felia.',
    'Blueberry Yogurt Cake': 'Prăjitură cu afine și iaurt',
    'Yogurt keeps this simple blueberry cake tender and moist.':
        'Iaurtul păstrează fragedă și umedă această prăjitură simplă cu afine.',
    '1. Heat the oven to 175°C and grease a round cake pan. 2. Beat butter and sugar, then add eggs, yogurt, and vanilla. 3. Fold in flour and blueberries; bake until the center tests clean.': '1. Încălzește cuptorul la 175°C și unge o formă rotundă. 2. Bate untul și zahărul, apoi adaugă ouăle, iaurtul și vanilia. 3. Încorporează făina și afinele; coace până când o scobitoare introdusă în centru iese curată.',
    'Easy Chocolate Mousse': 'Mousse simplu de ciocolată',
    'Whipped cream folded with melted chocolate makes a silky chilled dessert.':
        'Frișcă amestecată cu ciocolată topită pentru un desert rece și fin.',
    '1. Melt chocolate chips gently and cool until just warm. 2. Whip cream with sugar and vanilla to soft peaks. 3. Fold a spoonful of cream into the chocolate, then gently fold in the rest; chill until set and dust with cocoa.': '1. Topește ușor picăturile de ciocolată și lasă-le să se răcească până devin călduțe. 2. Bate smântâna pentru frișcă cu zahăr și vanilie până se formează vârfuri moi. 3. Încorporează o lingură de frișcă în ciocolată, apoi adaugă ușor restul; răcește până se întărește și presară cacao.',
    'Mango Yogurt Lassi': 'Lassi cu mango și iaurt',
    'A chilled mango and yogurt drink with a hint of cinnamon.':
        'Băutură rece cu mango și iaurt, aromată cu puțină scorțișoară.',
    '1. Peel and dice the mango. 2. Blend mango with yogurt, milk, honey, and cinnamon until smooth. 3. Chill briefly and serve cold.': '1. Curăță mango și taie-l cubulețe. 2. Mixează mango cu iaurt, lapte, miere și scorțișoară până devine fin. 3. Răcește puțin și servește rece.',
    'Mixed Berry Smoothie': 'Smoothie cu fructe de pădure',
    'Strawberries and blueberries blend into a refreshing yogurt smoothie.':
        'Căpșunile și afinele se transformă într-un smoothie răcoritor cu iaurt.',
    '1. Add strawberries, blueberries, yogurt, milk, and honey to a blender. 2. Blend until completely smooth. 3. Pour into chilled glasses and serve.': '1. Pune căpșunile, afinele, iaurtul, laptele și mierea într-un blender. 2. Mixează până când compoziția devine fină. 3. Toarnă în pahare răcite și servește.',
    'Ginger Lemon Tea': 'Ceai cu ghimbir și lămâie',
    'Black tea steeps with fresh ginger, lemon, and honey.':
        'Ceai negru infuzat cu ghimbir proaspăt, lămâie și miere.',
    '1. Bring water and sliced ginger to a gentle boil, then remove from the heat. 2. Add tea and steep to taste; strain into cups. 3. Stir in lemon juice and honey.': '1. Adu apa și ghimbirul feliat la un clocot ușor, apoi ia vasul de pe foc. 2. Adaugă ceaiul și lasă-l la infuzat după gust; strecoară în cești. 3. Amestecă sucul de lămâie și mierea.',
    'Homemade Hot Cocoa': 'Ciocolată caldă de casă',
    'Milk, cocoa, and chocolate chips make a cozy stovetop drink.':
        'Lapte, cacao și ciocolată pentru o băutură caldă și reconfortantă.',
    '1. Whisk cocoa and sugar with a little milk in a saucepan until smooth. 2. Add remaining milk and heat gently, stirring; add chocolate chips until melted. 3. Remove from heat, stir in vanilla, and serve warm.': '1. Amestecă într-o cratiță cacaoa și zahărul cu puțin lapte până devine fin. 2. Adaugă laptele rămas și încălzește ușor, amestecând; pune picăturile de ciocolată până se topesc. 3. Ia de pe foc, adaugă vanilia și servește cald.',
    'Pineapple Ginger Smoothie': 'Smoothie cu ananas și ghimbir',
    'Pineapple and lime brighten a creamy ginger yogurt blend.':
        'Ananasul și lime-ul dau prospețime unui smoothie cremos cu ghimbir și iaurt.',
    '1. Place pineapple, ginger, yogurt, milk, lime juice, and honey in a blender. 2. Blend until creamy and smooth. 3. Taste, adjust sweetness with honey, and serve cold.': '1. Pune ananasul, ghimbirul, iaurtul, laptele, sucul de lime și mierea în blender. 2. Mixează până devine cremos și fin. 3. Gustă, ajustează dulceața cu miere și servește rece.',
    'Cucumber Mint Cooler': 'Băutură răcoritoare cu castravete și mentă',
    'Cucumber, mint, and lime infuse a lightly sweet chilled drink.':
        'Castravetele, menta și lime-ul aromatizează o băutură rece, ușor dulce.',
    '1. Blend cucumber, mint, lime juice, honey, and water until smooth. 2. Strain into a jug and chill. 3. Pour over ice if desired and garnish with mint.': '1. Mixează castravetele, menta, sucul de lime, mierea și apa până devin fine. 2. Strecoară într-o carafă și răcește. 3. Toarnă peste gheață, dacă dorești, și decorează cu mentă.',
    'Banana Peanut Butter Smoothie': 'Smoothie cu banană și unt de arahide',
    'Banana, peanut butter, and yogurt blend into a filling drink.':
        'Banană, unt de arahide și iaurt într-o băutură sățioasă.',
    '1. Add bananas, peanut butter, milk, yogurt, and honey to a blender. 2. Blend until smooth and creamy. 3. Serve immediately in chilled glasses.': '1. Pune bananele, untul de arahide, laptele, iaurtul și mierea într-un blender. 2. Mixează până devine fin și cremos. 3. Servește imediat în pahare răcite.',
    'Orange Carrot Smoothie': 'Smoothie cu portocală și morcov',
    'Carrot and orange blend with yogurt for a sunny fruit drink.':
        'Morcovul și portocala se mixează cu iaurt pentru o băutură fructată.',
    '1. Peel and chop the carrot and oranges. 2. Blend with yogurt, honey, and lemon juice until smooth. 3. Add a little cold water if needed and serve.': '1. Curăță și toacă morcovul și portocalele. 2. Mixează cu iaurt, miere și suc de lămâie până devine fin. 3. Adaugă puțină apă rece dacă este nevoie și servește.',
    'Iced Vanilla Coffee': 'Cafea rece cu vanilie',
    'Chilled coffee is softened with milk and a touch of vanilla.':
        'Cafea răcită, îndulcită cu lapte și puțină vanilie.',
    '1. Brew strong coffee and let it cool completely. 2. Stir in vanilla and honey until dissolved. 3. Pour over ice and add milk to taste.': '1. Prepară o cafea tare și las-o să se răcească complet. 2. Amestecă vanilia și mierea până se dizolvă. 3. Toarnă peste gheață și adaugă lapte după gust.',
    'Peach and Berry Yogurt Bowl': 'Bol cu iaurt, piersici și fructe de pădure',
    'A cool bowl of Greek yogurt topped with fruit, honey, and oats.':
        'Un bol rece cu iaurt grecesc, fructe, miere și ovăz.',
    '1. Spoon Greek yogurt into bowls. 2. Top with sliced peach, strawberries, and blueberries. 3. Drizzle with honey and scatter oats over the fruit.': '1. Pune iaurtul grecesc în boluri. 2. Adaugă felii de piersică, căpșuni și afine. 3. Stropește cu miere și presară ovăz peste fructe.',

    // --- Formulări noi pentru substituții directe și unități de cantitate ---
    'sour cream': 'smântână',
    'Greek yogurt': 'iaurt grecesc',
    'can': 'conservă',
    'cans': 'conserve',
    'leaves': 'frunze',
    'head': 'căpățână',
  };
}
