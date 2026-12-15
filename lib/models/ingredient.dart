/// Model for an ingredient in the CookLogic app
///
/// This represents a single ingredient that can be used in recipes.
/// Each ingredient has a unique ID and a display name.
class Ingredient {
  final String id;
  final String name;
  final String? category; // Optional: e.g., "vegetables", "proteins", "dairy"

  /// Creates a new Ingredient
  ///
  /// [id] - Unique identifier for the ingredient (e.g., "egg", "flour-001")
  /// [name] - Display name for the ingredient (e.g., "Egg", "All-Purpose Flour")
  /// [category] - Optional category for grouping ingredients
  const Ingredient({
    required this.id,
    required this.name,
    this.category,
  });

  /// Creates an Ingredient from JSON data
  ///
  /// This is useful for loading ingredients from APIs or files
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
    );
  }

  /// Converts this Ingredient to JSON
  ///
  /// This is useful for saving ingredients to files or APIs
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
  };

  /// Creates a copy of this Ingredient with optional changes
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
