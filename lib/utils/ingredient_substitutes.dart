import '../models/ingredient.dart';
import '../data/sample_data.dart';

/// Clasă utilitară pentru substituenții de ingrediente din CookLogic
///
/// Oferă metode pentru găsirea și lucrul cu substituenți de ingrediente,
/// permițând utilizatorilor să prepare rețete chiar și atunci când le lipsesc
/// anumite ingrediente.
class IngredientSubstitutes {
  /// Corespondență manuală de la ID-urile ingredientelor la substituenții lor
  /// Include doar substituenți RELEVANȚI, potriviți din punct de vedere culinar
  static const Map<String, List<String>> _substitutionMap = {
    // Lactate - înlocuiri realiste (verificate ca substituții directe 1:1)
    'butter': ['margarine', 'olive_oil', 'vegetable_oil', 'ghee', 'coconut_oil'],
    'milk': ['yogurt', 'cream', 'evaporated_milk', 'almond_milk', 'soy_milk', 'oat_milk'],
    'yogurt': ['milk', 'cream', 'sour_cream'],
    'cream': ['milk', 'evaporated_milk'],
    // Iaurtul grecesc, în părți egale, poate înlocui smântâna acră în rețete.
    'sour_cream': ['extra_greek_yogurt'],

    // Carne - înlocuiri realiste
    'chicken': ['turkey'],
    'beef': ['lamb'],
    'pork': ['chicken'],
    'bacon': ['pork', 'ham'],

    // Uleiuri și grăsimi
    'olive_oil': ['vegetable_oil', 'butter', 'sunflower_oil'],
    'vegetable_oil': ['olive_oil', 'sunflower_oil', 'butter'],
    'sunflower_oil': ['olive_oil', 'vegetable_oil'],

    // Făină și cereale
    'rice': ['quinoa', 'couscous'],
    'pasta': ['rice', 'quinoa'],

    // Legume
    'tomato': ['tomato_sauce'],
    'onion': ['shallot', 'leek'],
    'garlic': ['shallot', 'garlic_powder'],
    'potato': ['sweet_potato'],
    'carrot': ['parsnip'],
    'spinach': ['kale', 'swiss_chard'],
    'lettuce': ['spinach', 'cabbage'],
    'bell_pepper': ['tomato', 'zucchini'],

    // Fructe
    'apple': ['pear'],
    'banana': ['mango'],
    'lemon': ['lime'],
    'orange': ['lemon', 'grapefruit'],

    // Îndulcitori
    'sugar': ['honey', 'maple_syrup'],
    'honey': ['sugar', 'maple_syrup'],
    'maple_syrup': ['honey', 'sugar'],

    // Condimente și ierburi
    'oregano': ['thyme', 'basil', 'marjoram'],
    'cinnamon': ['nutmeg', 'allspice'],

    // Condimente
    'vinegar': ['lemon', 'lime'],

    // Altele
    'water': [], // Fără substituenți pentru apă
  };

  /// Întoarce substituenții pentru un ID de ingredient specific
  ///
  /// [ingredientId] - ID-ul ingredientului pentru care se caută substituenți
  ///
  /// Întoarce o listă de ID-uri de ingrediente substituente, sau o listă goală dacă nu există
  static List<String> getSubstitutes(String ingredientId) {
    return _substitutionMap[ingredientId] ?? [];
  }

  /// Întoarce obiectele Ingredient substituente pentru un ID de ingredient specific
  ///
  /// [ingredientId] - ID-ul ingredientului pentru care se caută substituenți
  ///
  /// Întoarce o listă de obiecte Ingredient care pot înlocui ingredientul dat
  static List<Ingredient> getSubstituteIngredients(String ingredientId) {
    final substituteIds = getSubstitutes(ingredientId);
    return substituteIds
        .map((id) => SampleData.findIngredientById(id))
        .where((ingredient) => ingredient != null)
        .cast<Ingredient>()
        .toList();
  }

  /// Verifică dacă un ingredient are substituenți definiți
  ///
  /// [ingredientId] - ID-ul ingredientului de verificat
  ///
  /// Întoarce true dacă există substituenți, false altfel
  static bool hasSubstitutes(String ingredientId) {
    return _substitutionMap.containsKey(ingredientId) && _substitutionMap[ingredientId]!.isNotEmpty;
  }

  /// Întoarce substituenții pentru o listă de ingrediente lipsă
  ///
  /// [missingIngredients] - Lista obiectelor Ingredient lipsă
  ///
  /// Întoarce o hartă de la Ingredient lipsă la substituenții săi disponibili
  static Map<Ingredient, List<Ingredient>> getSubstitutesForMissingIngredients(
    List<Ingredient> missingIngredients,
  ) {
    final result = <Ingredient, List<Ingredient>>{};

    for (final ingredient in missingIngredients) {
      final substitutes = getSubstituteIngredients(ingredient.id);
      if (substitutes.isNotEmpty) {
        result[ingredient] = substitutes;
      }
    }

    return result;
  }

  /// Verifică dacă toate ingredientele lipsă au substituenți
  ///
  /// [missingIngredients] - Lista obiectelor Ingredient lipsă
  ///
  /// Întoarce true dacă TOATE ingredientele lipsă au cel puțin un substituent
  static bool allMissingHaveSubstitutes(List<Ingredient> missingIngredients) {
    if (missingIngredients.isEmpty) return true; // Le are deja pe toate

    // Verifică dacă TOATE ingredientele lipsă au substituenți
    return missingIngredients.every((ingredient) => hasSubstitutes(ingredient.id));
  }

  /// Întoarce numărul de ingrediente lipsă care au substituenți
  ///
  /// [missingIngredients] - Lista obiectelor Ingredient lipsă
  ///
  /// Întoarce numărul ingredientelor lipsă cu substituenți disponibili
  static int getMissingWithSubstitutesCount(List<Ingredient> missingIngredients) {
    return missingIngredients.where((ingredient) => hasSubstitutes(ingredient.id)).length;
  }

  /// Întoarce numărul de ingrediente lipsă fără substituenți
  ///
  /// [missingIngredients] - Lista obiectelor Ingredient lipsă
  ///
  /// Întoarce numărul ingredientelor lipsă care NU au substituenți
  static int getMissingWithoutSubstitutesCount(List<Ingredient> missingIngredients) {
    return missingIngredients.where((ingredient) => !hasSubstitutes(ingredient.id)).length;
  }

  /// Verifică dacă un ID de ingredient specific are substituenți
  ///
  /// [ingredientId] - ID-ul ingredientului de verificat
  ///
  /// Întoarce true dacă există substituenți
  static bool ingredientHasSubstitutes(String ingredientId) {
    return hasSubstitutes(ingredientId);
  }
}
