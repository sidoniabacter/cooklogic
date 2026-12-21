import '../data/sample_data.dart';
import '../models/recipe.dart';
import 'app_localization.dart';
import 'content_localization.dart';

/// Întoarce instrucțiunile rețetei localizate pentru afișare, cu
/// substituenții selecționați aplicați. Datele canonice ale rețetei nu sunt
/// niciodată modificate.
String localizedRecipeInstructions(
  Recipe recipe,
  Set<String> selectedSubstitutes,
) {
  final replacements = <String, String>{};

  if (selectedSubstitutes.contains('margarine')) {
    replacements['butter'] = 'margarine';
  } else if (selectedSubstitutes.contains('vegetable_oil')) {
    replacements['butter'] = 'vegetable oil';
  } else if (selectedSubstitutes.contains('coconut_oil')) {
    replacements['butter'] = 'coconut oil';
  }

  if (selectedSubstitutes.contains('extra_greek_yogurt')) {
    replacements['sour cream'] = 'Greek yogurt';
  }

  if (selectedSubstitutes.contains('honey')) {
    replacements['sugar'] = 'honey';
  } else if (selectedSubstitutes.contains('brown_sugar')) {
    replacements['sugar'] = 'brown sugar';
  }

  if (selectedSubstitutes.contains('almond_milk')) {
    replacements['milk'] = 'almond milk';
  } else if (selectedSubstitutes.contains('soy_milk')) {
    replacements['milk'] = 'soy milk';
  } else if (selectedSubstitutes.contains('oat_milk')) {
    replacements['milk'] = 'oat milk';
  }

  if (replacements.isEmpty) return trRecipeInstructions(recipe);

  final isBuiltIn = SampleData.isBuiltInRecipe(recipe.id);
  var instructions = trRecipeInstructions(recipe);
  var replaced = false;

  for (final entry in replacements.entries) {
    final localizedOriginal = tr(entry.key);
    final localizedSubstitute = tr(entry.value);
    if (localizedOriginal != entry.key && instructions.contains(localizedOriginal)) {
      instructions = instructions.replaceAll(
        localizedOriginal,
        localizedSubstitute,
      );
      replaced = true;
    } else if (instructions.contains(entry.key)) {
      // Înlocuiește termenii sursă atât timp cât nu există o potrivire
      // într-un dicționar tradus.
      instructions = instructions.replaceAll(entry.key, entry.value);
      replaced = true;
    }
  }

  if (!replaced && isBuiltIn) {
    final canonicalModified = _applyEnglishReplacements(
      recipe.instructions,
      replacements,
    );
    return trCustomContent(canonicalModified);
  }
  return instructions;
}

/// Aplică direct pe [instructions] (textul canonic în engleză) fiecare
/// înlocuire din [replacements].
String _applyEnglishReplacements(
  String instructions,
  Map<String, String> replacements,
) {
  var result = instructions;
  for (final entry in replacements.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result;
}
