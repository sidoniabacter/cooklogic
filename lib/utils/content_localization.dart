import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'app_localization.dart';

/// Traduc textul ingredientului integrat și textul ingredientului adăugat de utilizator.
String trIngredientContent(Ingredient ingredient, String content) {
  return SampleData.isBuiltInIngredient(ingredient.id) ? tr(content) : trCustomContent(content);
}

/// Traduc textul rețetei integrate și textul rețetei adăugate de utilizator.
String trRecipeContent(Recipe recipe, String content) {
  return SampleData.isBuiltInRecipe(recipe.id) ? tr(content) : trCustomContent(content);
}

/// Întoarce numele localizat al ingredientului.
String trIngredientName(Ingredient ingredient) => trIngredientContent(ingredient, ingredient.name);

/// Întoarce titlul localizat al rețetei.
String trRecipeTitle(Recipe recipe) {
  if (_isBulkRecipe(recipe) && AppLocalization.locale == romanianLocale) {
    return _bulkTitle(recipe.title) ?? trRecipeContent(recipe, recipe.title);
  }
  return trRecipeContent(recipe, recipe.title);
}

/// Întoarce descrierea localizată a rețetei.
String trRecipeDescription(Recipe recipe) {
  if (_isBulkRecipe(recipe) && AppLocalization.locale == romanianLocale) {
    return _bulkDescription(recipe.description) ?? trRecipeContent(recipe, recipe.description);
  }
  return trRecipeContent(recipe, recipe.description);
}

/// Întoarce instrucțiunile localizate ale rețetei.
String trRecipeInstructions(Recipe recipe) {
  if (_isBulkRecipe(recipe) && AppLocalization.locale == romanianLocale) {
    return _bulkInstructionsRo[recipe.instructions] ?? trRecipeContent(recipe, recipe.instructions);
  }
  return trRecipeContent(recipe, recipe.instructions);
}

bool _isBulkRecipe(Recipe recipe) => recipe.id.startsWith('bulk_');

/// Construiește titlul românesc din vocabularul finit al generatorului bulk.
String? _bulkTitle(String title) {
  final parts = title.split(' ');
  if (parts.length != 3) return null;

  final adjective = _bulkAdjectivesRo[parts[0]];
  final dishType = _bulkDishTypesRo[parts[1]];
  final category = _bulkCategoriesRo[parts[2]];
  if (adjective == null || dishType == null || category == null) return null;

  return '$dishType ($category) - $adjective';
}

final _bulkDescriptionPattern = RegExp(
  r'^A (\w+) recipe made with (.+) and more\.$',
);

/// Traduce descrierea bulk fără a modifica textul canonic englezesc.
String? _bulkDescription(String description) {
  final match = _bulkDescriptionPattern.firstMatch(description);
  if (match == null) return null;

  final category = _bulkCategoriesRo[match.group(1)!];
  if (category == null) return null;

  final ingredientNames = <String>[];
  for (final id in match.group(2)!.split(', ')) {
    final ingredient = SampleData.findIngredientById(id);
    if (ingredient == null || !AppLocalization.hasDictionaryEntry(ingredient.name)) {
      return null;
    }
    ingredientNames.add(AppLocalization.translateDictionary(ingredient.name));
  }

  return 'O rețetă de $category realizată cu ${ingredientNames.join(', ')} și altele.';
}

/// Vocabularul românesc pentru titlurile generate procedural.
const _bulkAdjectivesRo = <String, String>{
  'Quick': 'Rapid',
  'Easy': 'Ușor',
  'Fresh': 'Proaspăt',
  'Hearty': 'Consistent',
  'Savory': 'Savuros',
  'Simple': 'Simplu',
  'Tasty': 'Delicios',
  'Warm': 'Cald',
  'Cold': 'Rece',
  'Rich': 'Bogat',
  'Light': 'Ușor',
  'Classic': 'Clasic',
  'Homemade': 'Casnic',
  'Delicious': 'Delicios',
  'Spicy': 'Picant',
  'Mild': 'Blând',
  'Creamy': 'Cremos',
  'Crispy': 'Crocan',
  'Golden': 'Auriu',
  'Zesty': 'Aromat',
};

const _bulkDishTypesRo = <String, String>{
  'Bowl': 'bol',
  'Plate': 'farfurie',
  'Skillet': 'tigaie',
  'Bake': 'preparat la cuptor',
  'Mash': 'piure',
  'Stack': 'stivă',
  'Salad': 'salată',
  'Wrap': 'wrap',
  'Sandwich': 'sandviș',
  'Soup': 'supă',
  'Casserole': 'tocană la cuptor',
  'Stew': 'tocăniță',
  'Treat': 'preparat dulce',
  'Pudding': 'pudding',
  'Bar': 'bară',
  'Cake': 'prăjitură',
  'Smoothie': 'smoothie',
  'Tea': 'ceai',
  'Cooler': 'băutură răcoritoare',
  'Latte': 'latte',
  'Juice': 'suc',
  'Drink': 'băutură',
};

const _bulkCategoriesRo = <String, String>{
  'breakfast': 'mic dejun',
  'lunch': 'prânz',
  'dinner': 'cină',
  'dessert': 'desert',
  'drinks': 'băuturi',
};

const _bulkInstructionsRo = <String, String>{
  '1. Prepare the ingredients. 2. Cook until done. 3. Season to taste. 4. Serve.': '1. Prepară ingredientele. 2. Gătește până când sunt gata. 3. Condimentează după gust. 4. Servește.',
};
