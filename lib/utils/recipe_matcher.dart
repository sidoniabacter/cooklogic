import '../models/recipe.dart';

/// Clasă utilitară pentru potrivirea rețetelor în funcție de ingredientele
/// disponibile
///
/// Clasa oferă metode pentru găsirea rețetelor care pot fi preparate cu
/// ingredientele pe care le are la dispoziție utilizatorul.
class RecipeMatcher {
  /// Calculează procentajul de potrivire pentru fiecare rețetă într-o singură trecere
  ///
  /// Convertește [userIngredientIds] într-un Set o singură dată și calculează
  /// procentajul de potrivire al fiecărei rețete plecând de la el, astfel încât
  /// apelanții pot filtra, sorta și afișa scorurile fără să le recalculeze la
  /// fiecare utilizare.
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce fiecare rețetă asociată cu procentajul de potrivire (0.0 până la 1.0)
  static Map<Recipe, double> calculateMatchPercentages({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final userSet = userIngredientIds.toSet();
    return {
      for (final recipe in allRecipes) recipe: recipe.calculateMatchPercentageFromSet(userSet),
    };
  }

  /// Filtrează rețetele al căror scor din [matchScores] atinge [minMatchThreshold]
  /// și le sortează după procentajul de potrivire (descrescător)
  ///
  /// Complement al [calculateMatchPercentages]; echivalent cu
  /// [findMatchingRecipes], dar reutilizează scorurile precalculat în loc să
  /// le recalculeze.
  ///
  /// [matchScores] - Rețete asociate cu procentajul de potrivire, așa cum sunt
  /// întoarse de [calculateMatchPercentages]
  /// [minMatchThreshold] - Procentajul minim de potrivire cerut (implicit: 0.5 = 50%)
  ///
  /// Întoarce o listă de rețete potrivite, sortate după procentajul de potrivire (descrescător)
  static List<Recipe> findMatchingRecipesFromScores(
    Map<Recipe, double> matchScores, {
    double minMatchThreshold = 0.5,
  }) {
    final matchingRecipes = matchScores.entries
        .where((entry) => entry.value >= minMatchThreshold)
        .map((entry) => entry.key)
        .toList();

    matchingRecipes.sort(
      (a, b) => matchScores[b]!.compareTo(matchScores[a]!),
    );

    return matchingRecipes;
  }

  /// Găsește toate rețetele care corespund ingredientelor utilizatorului
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [minMatchThreshold] - Procentajul minim de potrivire cerut (implicit: 0.5 = 50%)
  ///
  /// Întoarce o listă de rețete potrivite, sortate după procentajul de potrivire (descrescător)
  static List<Recipe> findMatchingRecipes({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.5,
  }) {
    // Filtrează rețetele care ating pragul minim
    final matchingRecipes = allRecipes.where((recipe) {
      return recipe.calculateMatchPercentage(userIngredientIds) >= minMatchThreshold;
    }).toList();

    // Sortează după procentajul de potrivire (cel mai mare întâi)
    matchingRecipes.sort((a, b) {
      final matchA = a.calculateMatchPercentage(userIngredientIds);
      final matchB = b.calculateMatchPercentage(userIngredientIds);
      return matchB.compareTo(matchA); // Ordine descrescătoare
    });

    return matchingRecipes;
  }

  /// Găsește rețetele cu potrivire exactă (100%)
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o listă de rețete pentru care utilizatorul are TOATE ingredientele cerute
  static List<Recipe> findExactMatches({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    return allRecipes.where((recipe) {
      return recipe.canBeMadeWith(userIngredientIds, minMatchThreshold: 1.0);
    }).toList();
  }

  /// Găsește rețetele care pot fi preparate cu ingredientele utilizatorului,
  /// dar cărora le pot lipsi unele ingrediente opționale
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [minMatchThreshold] - Procentajul minim de potrivire (implicit: 0.7 = 70%)
  ///
  /// Întoarce o listă de potriviri parțiale
  static List<Recipe> findPartialMatches({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.7,
  }) {
    return allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      return matchPercentage >= minMatchThreshold && matchPercentage < 1.0;
    }).toList();
  }

  /// Grupează rețetele după categoriile de procentaj de potrivire
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o hartă ale cărei chei sunt intervale de procentaj de potrivire
  /// și ale cărei valori sunt liste de rețete
  static Map<String, List<Recipe>> groupByMatchQuality({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final exactMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final highMatches = findPartialMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: 0.7,
    );

    final mediumMatches =
        findPartialMatches(
          allRecipes: allRecipes,
          userIngredientIds: userIngredientIds,
          minMatchThreshold: 0.5,
        ).where((recipe) {
          return !highMatches.contains(recipe) &&
              recipe.calculateMatchPercentage(userIngredientIds) < 0.7;
        }).toList();

    final lowMatches = allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      return matchPercentage >= 0.2 && matchPercentage < 0.5;
    }).toList();

    return {
      'Exact Matches (100%)': exactMatches,
      'High Matches (70-99%)': highMatches,
      'Medium Matches (50-69%)': mediumMatches,
      'Low Matches (20-49%)': lowMatches,
    };
  }

  /// Găsește cea mai bună rețetă potrivită
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [minMatchThreshold] - Procentajul minim de potrivire cerut
  ///
  /// Întoarce rețeta cu cel mai mare procentaj de potrivire, sau null dacă niciuna nu se potrivește
  static Recipe? findBestMatch({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.0,
  }) {
    final matchingRecipes = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: minMatchThreshold,
    );

    return matchingRecipes.isNotEmpty ? matchingRecipes.first : null;
  }

  /// Calculează statistici despre potrivire plecând de la scoruri precalculat
  ///
  /// Complement al [calculateMatchPercentages]; echivalent cu
  /// [getMatchingStats], dar derivă toate valorile din [matchScores] în loc
  /// să reia trecerile de potrivire și sortare.
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [matchScores] - Rețete asociate cu procentajul de potrivire, așa cum sunt
  /// întoarse de [calculateMatchPercentages]
  ///
  /// Întoarce o hartă cu statistici de potrivire
  static Map<String, dynamic> getMatchingStatsFromScores({
    required List<Recipe> allRecipes,
    required Map<Recipe, double> matchScores,
  }) {
    var totalMatchScore = 0.0;
    var totalMatches = 0;
    var exactMatchCount = 0;
    double bestMatchPercentage = 0.0;

    for (final score in matchScores.values) {
      totalMatchScore += score;
      if (score >= 0.5) totalMatches++;
      if (score >= 1.0) exactMatchCount++;
      if (score > bestMatchPercentage) bestMatchPercentage = score;
    }

    final totalRecipes = allRecipes.length;
    final matchPercentage = totalRecipes > 0 ? totalMatches / totalRecipes : 0.0;
    final averageMatch = totalRecipes > 0 ? totalMatchScore / totalRecipes : 0.0;

    return {
      'totalRecipes': totalRecipes,
      'totalMatches': totalMatches,
      'exactMatches': exactMatchCount,
      'partialMatches': totalMatches - exactMatchCount,
      'matchPercentage': matchPercentage,
      'averageMatchScore': averageMatch,
      'bestMatchPercentage': bestMatchPercentage,
    };
  }

  /// Calculează statistici despre potrivire
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o hartă cu statistici de potrivire
  static Map<String, dynamic> getMatchingStats({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final matchingRecipes = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final exactMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final totalRecipes = allRecipes.length;
    final totalMatches = matchingRecipes.length;
    final exactMatchCount = exactMatches.length;
    final matchPercentage = totalRecipes > 0 ? totalMatches / totalRecipes : 0.0;

    // Calculează procentajul mediu de potrivire pentru toate rețetele
    double totalMatchScore = 0.0;
    for (final recipe in allRecipes) {
      totalMatchScore += recipe.calculateMatchPercentage(userIngredientIds);
    }
    final averageMatch = totalRecipes > 0 ? totalMatchScore / totalRecipes : 0.0;

    return {
      'totalRecipes': totalRecipes,
      'totalMatches': totalMatches,
      'exactMatches': exactMatchCount,
      'partialMatches': totalMatches - exactMatchCount,
      'matchPercentage': matchPercentage,
      'averageMatchScore': averageMatch,
      'bestMatchPercentage': matchingRecipes.isNotEmpty
          ? matchingRecipes.first.calculateMatchPercentage(userIngredientIds)
          : 0.0,
    };
  }

  /// Găsește rețetele care pot fi preparate cu substituenți
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [minMatchThreshold] - Procentajul minim de potrivire cerut (implicit: 0.0)
  ///
  /// Întoarce o listă de rețete în care TOATE ingredientele lipsă au substituenți,
  /// sortate după procentajul de potrivire (descrescător)
  static List<Recipe> findRecipesMakeableWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.0,
  }) {
    final matchingRecipes = allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      final canBeMadeWithSubs = recipe.canBeMadeWithSubstitutions(userIngredientIds);
      return matchPercentage >= minMatchThreshold && canBeMadeWithSubs;
    }).toList();

    // Sortează după procentajul de potrivire (cel mai mare întâi)
    matchingRecipes.sort((a, b) {
      final matchA = a.calculateMatchPercentage(userIngredientIds);
      final matchB = b.calculateMatchPercentage(userIngredientIds);
      return matchB.compareTo(matchA);
    });

    return matchingRecipes;
  }

  /// Grupează rețetele după starea substituenților
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o hartă ale cărei chei sunt categorii de stare
  /// și ale cărei valori sunt liste de rețete
  static Map<String, List<Recipe>> groupBySubstitutionStatus({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final perfectMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final makeableWithSubs = findRecipesMakeableWithSubstitutions(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    ).where((recipe) => !perfectMatches.contains(recipe)).toList();

    final partialWithSubs = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'partial_with_substitutions' &&
          !perfectMatches.contains(recipe) &&
          !makeableWithSubs.contains(recipe);
    }).toList();

    final notMakeable = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'not_makeable' &&
          !perfectMatches.contains(recipe) &&
          !makeableWithSubs.contains(recipe) &&
          !partialWithSubs.contains(recipe);
    }).toList();

    return {
      'Perfect Matches': perfectMatches,
      'Makeable with Substitutions': makeableWithSubs,
      'Partial with Substitutions': partialWithSubs,
      'Not Makeable': notMakeable,
    };
  }

  /// Găsește cea mai bună rețetă potrivită, luând în calcul și substituenții
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce cea mai bună rețetă potrivită (luând în calcul substituenții),
  /// sau null dacă nu există
  static Recipe? findBestMatchWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    // Încearcă mai întâi potrivirile perfecte
    final perfectMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );
    if (perfectMatches.isNotEmpty) {
      return perfectMatches.first;
    }

    // Apoi încearcă varianta preparabilă cu substituenți
    final makeableWithSubs = findRecipesMakeableWithSubstitutions(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );
    if (makeableWithSubs.isNotEmpty) {
      return makeableWithSubs.first;
    }

    // Apoi încearcă varianta parțială cu substituenți
    final partialWithSubs = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'partial_with_substitutions';
    }).toList();
    if (partialWithSubs.isNotEmpty) {
      return partialWithSubs.first;
    }

    // În final, întoarce orice potrivire
    final anyMatches = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: 0.0,
    );
    return anyMatches.isNotEmpty ? anyMatches.first : null;
  }

  /// Calculează statistici care includ și informații despre substituenți
  ///
  /// [allRecipes] - Lista completă a tuturor rețetelor disponibile
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o hartă cu statistici de potrivire și de substituenți
  static Map<String, dynamic> getMatchingStatsWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final stats = getMatchingStats(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final groups = groupBySubstitutionStatus(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    stats.addAll({
      'perfectMatchCount': groups['Perfect Matches']?.length ?? 0,
      'makeableWithSubstitutionsCount': groups['Makeable with Substitutions']?.length ?? 0,
      'partialWithSubstitutionsCount': groups['Partial with Substitutions']?.length ?? 0,
      'notMakeableCount': groups['Not Makeable']?.length ?? 0,
    });

    return stats;
  }
}
