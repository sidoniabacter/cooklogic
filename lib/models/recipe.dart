import 'ingredient.dart';
import '../data/sample_data.dart';
import '../utils/ingredient_substitutes.dart';

/// Model pentru o rețetă în aplicația CookLogic
///
/// O rețetă conține o listă de ingrediente necesare și instrucțiuni
/// pentru prepararea preparatului.
class Recipe {
  final String id;
  final String title;
  final String description;
  final List<String> requiredIngredientIds; // Lista ID-urilor de ingrediente necesare
  final Map<String, String>
  ingredientQuantities; // ID de ingredient -> cantitate, ex. "2 tbsp", "6 pieces"
  final String instructions;
  final int prepTimeMinutes; // Timpul de preparare, în minute
  final int servings; // Numărul de porții
  final String? imageUrl; // Opțional: URL către imaginea rețetei
  final String category; // ex. "breakfast", "lunch", "dinner", "dessert"
  final double difficulty; // 1.0 (ușor) până la 5.0 (greu)

  /// Creează o nouă Rețetă
  ///
  /// [id] - Identificator unic pentru rețetă
  /// [title] - Numele rețetei (ex. "Scrambled Eggs")
  /// [description] - Descriere scurtă a preparatului
  /// [requiredIngredientIds] - Lista ID-urilor de ingrediente necesare pentru această rețetă
  /// [instructions] - Instrucțiuni pas cu pas pentru prepararea preparatului
  /// [prepTimeMinutes] - Timpul de preparare, în minute
  /// [servings] - Numărul de porții pe care le obține această rețetă
  /// [imageUrl] - URL opțional către o imagine a rețetei
  /// [category] - Categoria rețetei
  /// [difficulty] - Nivelul de dificultate, de la 1.0 (ușor) la 5.0 (greu)
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredIngredientIds,
    this.ingredientQuantities = const {},
    required this.instructions,
    this.prepTimeMinutes = 0,
    this.servings = 1,
    this.imageUrl,
    this.category = 'other',
    this.difficulty = 1.0,
  });

  /// Creează o Rețetă din date JSON
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      requiredIngredientIds: List<String>.from(json['requiredIngredientIds'] as List),
      ingredientQuantities:
          (json['ingredientQuantities'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value as String),
          ) ??
          const {},
      instructions: json['instructions'] as String,
      prepTimeMinutes: json['prepTimeMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 1,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String? ?? 'other',
      difficulty: (json['difficulty'] as num?)?.toDouble() ?? 1.0,
    );
  }

  /// Convertește această Rețetă în JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'requiredIngredientIds': requiredIngredientIds,
    'ingredientQuantities': ingredientQuantities,
    'instructions': instructions,
    'prepTimeMinutes': prepTimeMinutes,
    'servings': servings,
    'imageUrl': imageUrl,
    'category': category,
    'difficulty': difficulty,
  };

  /// Creează o copie a acestei Rețete cu modificări opționale
  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? requiredIngredientIds,
    Map<String, String>? ingredientQuantities,
    String? instructions,
    int? prepTimeMinutes,
    int? servings,
    String? imageUrl,
    String? category,
    double? difficulty,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredIngredientIds: requiredIngredientIds ?? this.requiredIngredientIds,
      ingredientQuantities: ingredientQuantities ?? this.ingredientQuantities,
      instructions: instructions ?? this.instructions,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      servings: servings ?? this.servings,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  /// Calculează procentul de potrivire între ingredientele utilizatorului și această rețetă
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce un double între 0.0 și 1.0 care reprezintă procentul de potrivire
  /// 0.0 = niciun ingredient nu se potrivește
  /// 1.0 = toate ingredientele necesare sunt disponibile
  double calculateMatchPercentage(List<String> userIngredientIds) {
    return calculateMatchPercentageFromSet(userIngredientIds.toSet());
  }

  /// Calculează procentul de potrivire pornind de la un Set de ID-uri de ingrediente ale utilizatorului
  ///
  /// Același rezultat ca [calculateMatchPercentage], dar căutarea în Set este O(1)
  /// pentru fiecare ingredient necesar. Folosește această metodă când aceleași ID-uri de
  /// ingrediente sunt verificate împotriva multor rețete într-o singură trecere
  /// (ex. filtrare/sortare de listă), convertind lista într-un Set o singură dată,
  /// prin [calculateMatchPercentages].
  ///
  /// [userIngredientIds] - Set de ID-uri de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce un double între 0.0 și 1.0 care reprezintă procentul de potrivire
  /// 0.0 = niciun ingredient nu se potrivește
  /// 1.0 = toate ingredientele necesare sunt disponibile
  double calculateMatchPercentageFromSet(Set<String> userIngredientIds) {
    if (requiredIngredientIds.isEmpty) return 0.0;

    // Numără câte ingrediente necesare are utilizatorul
    final matchingCount = requiredIngredientIds
        .where((ingredientId) => userIngredientIds.contains(ingredientId))
        .length;

    // Calculează procentul
    return matchingCount / requiredIngredientIds.length;
  }

  /// Verifică dacă această rețetă poate fi preparată cu ingredientele utilizatorului
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [minMatchThreshold] - Procentul minim de potrivire cerut (implicit: 1.0 = 100%)
  ///
  /// Întoarce true dacă rețeta poate fi preparată (atinge sau depășește pragul)
  bool canBeMadeWith(
    List<String> userIngredientIds, {
    double minMatchThreshold = 1.0,
  }) {
    return calculateMatchPercentage(userIngredientIds) >= minMatchThreshold;
  }

  /// Obține lista ingredientelor lipsă pentru această rețetă
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [allIngredients] - Lista completă a tuturor ingredientelor disponibile
  ///
  /// Întoarce o listă de obiecte Ingredient care sunt necesare, dar lipsesc
  List<Ingredient> getMissingIngredients(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final missingIds = requiredIngredientIds
        .where((id) => !userIngredientIds.contains(id))
        .toList();

    return allIngredients.where((ingredient) => missingIds.contains(ingredient.id)).toList();
  }

  /// Obține lista ingredientelor pe care le are utilizatorul pentru această rețetă
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [allIngredients] - Lista completă a tuturor ingredientelor disponibile
  ///
  /// Întoarce o listă de obiecte Ingredient pe care le are utilizatorul și sunt necesare
  List<Ingredient> getAvailableIngredients(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final availableIds = requiredIngredientIds
        .where((id) => userIngredientIds.contains(id))
        .toList();

    return allIngredients.where((ingredient) => availableIds.contains(ingredient.id)).toList();
  }

  /// Obține ingredientele lipsă împreună cu substitutele disponibile
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  /// [allIngredients] - Lista completă a tuturor ingredientelor disponibile
  ///
  /// Întoarce o hartă de la fiecare Ingredient lipsă la lista de ingrediente de substituție
  Map<Ingredient, List<Ingredient>> getMissingIngredientsWithSubstitutes(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final missing = getMissingIngredients(userIngredientIds, allIngredients);
    return IngredientSubstitutes.getSubstitutesForMissingIngredients(missing);
  }

  /// Verifică dacă această rețetă poate fi preparată cu substituții
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce true dacă TOATE ingredientele lipsă au cel puțin un substitut
  bool canBeMadeWithSubstitutions(List<String> userIngredientIds) {
    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    return IngredientSubstitutes.allMissingHaveSubstitutes(missing);
  }

  /// Calculează procentul de potrivire, incluzând substituțiile
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce un double care reprezintă procentul efectiv de potrivire (0.0 până la 1.0),
  /// ținând cont că ingredientele lipsă cu substitute contează ca potriviri parțiale
  double calculateMatchPercentageWithSubstitutions(List<String> userIngredientIds) {
    if (requiredIngredientIds.isEmpty) return 0.0;

    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    final missingCount = missing.length;
    final totalCount = requiredIngredientIds.length;

    if (missingCount == 0) return 1.0;

    // Numără câte ingrediente lipsă au substitute
    final withSubstitutes = missing
        .where((ingredient) => IngredientSubstitutes.hasSubstitutes(ingredient.id))
        .length;

    // Calculează potrivirea efectivă:
    // - Fiecare ingredient cu substitute contează ca 0.75 (potrivire parțială)
    // - Fiecare ingredient fără substitute contează ca 0 (fără potrivire)
    // - Fiecare ingredient disponibil contează ca 1.0 (potrivire deplină)
    final availableCount = totalCount - missingCount;
    final effectiveScore = availableCount + (withSubstitutes * 0.75);

    return effectiveScore / totalCount;
  }

  /// Obține starea substituțiilor pentru această rețetă
  ///
  /// [userIngredientIds] - Lista ID-urilor de ingrediente pe care le are utilizatorul
  ///
  /// Întoarce o hartă cu informații despre substituții
  Map<String, dynamic> getSubstitutionStatus(List<String> userIngredientIds) {
    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    final missingCount = missing.length;

    if (missingCount == 0) {
      return {
        'status': 'perfect',
        'missingCount': 0,
        'withSubstitutes': 0,
        'withoutSubstitutes': 0,
        'canBeMade': true,
        'canBeMadeWithSubstitutions': true,
      };
    }

    final withSubstitutes = IngredientSubstitutes.getMissingWithSubstitutesCount(missing);
    final withoutSubstitutes = missingCount - withSubstitutes;
    final canBeMade = missingCount == 0;
    final canBeMadeWithSubs = withoutSubstitutes == 0;

    String status;
    if (canBeMade) {
      status = 'perfect';
    } else if (canBeMadeWithSubs) {
      status = 'makeable_with_substitutions';
    } else if (withSubstitutes > 0) {
      status = 'partial_with_substitutions';
    } else {
      status = 'not_makeable';
    }

    return {
      'status': status,
      'missingCount': missingCount,
      'withSubstitutes': withSubstitutes,
      'withoutSubstitutes': withoutSubstitutes,
      'canBeMade': canBeMade,
      'canBeMadeWithSubstitutions': canBeMadeWithSubs,
    };
  }

  @override
  /// Întoarce o reprezentare textuală a obiectului.
  String toString() {
    return 'Recipe(id: $id, title: $title, requiredIngredients: $requiredIngredientIds, quantities: $ingredientQuantities)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Recipe &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.requiredIngredientIds == requiredIngredientIds &&
        other.ingredientQuantities == ingredientQuantities &&
        other.instructions == instructions &&
        other.prepTimeMinutes == prepTimeMinutes &&
        other.servings == servings &&
        other.imageUrl == imageUrl &&
        other.category == category &&
        other.difficulty == difficulty;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        requiredIngredientIds.hashCode ^
        ingredientQuantities.hashCode ^
        instructions.hashCode ^
        prepTimeMinutes.hashCode ^
        servings.hashCode ^
        imageUrl.hashCode ^
        category.hashCode ^
        difficulty.hashCode;
  }
}
