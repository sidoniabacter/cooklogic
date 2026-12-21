/// Model pentru un ingredient în aplicația CookLogic
///
/// Reprezintă un singur ingredient care poate fi folosit în rețete.
/// Fiecare ingredient are un ID unic și un nume afișat.
class Ingredient {
  final String id;
  final String name;
  final String? category; // Opțional: ex. "vegetables", "proteins", "dairy"

  /// Creează un nou Ingredient
  ///
  /// [id] - Identificator unic pentru ingredient (ex. "egg", "flour-001")
  /// [name] - Numele afișat al ingredientului (ex. "Egg", "All-Purpose Flour")
  /// [category] - Categorie opțională pentru gruparea ingredientelor
  const Ingredient({
    required this.id,
    required this.name,
    this.category,
  });

  /// Creează un Ingredient din date JSON
  ///
  /// Este util pentru încărcarea ingredientelor din API-uri sau fișiere
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
    );
  }

  /// Convertește acest Ingredient în JSON
  ///
  /// Este util pentru salvarea ingredientelor în fișiere sau API-uri
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
  };

  /// Creează o copie a acestui Ingredient cu modificări opționale
  Ingredient copyWith({
    String? id,
    String? name,
    String? category,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
    );
  }

  @override
  /// Întoarce o reprezentare textuală a obiectului.
  String toString() => 'Ingredient(id: $id, name: $name, category: $category)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ingredient &&
        other.id == id &&
        other.name == name &&
        other.category == category;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ category.hashCode;
}
