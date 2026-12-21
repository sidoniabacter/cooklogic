/// Model de utilizator pentru CookLogic
///
/// Reprezintă un utilizator care poate crea și salva rețete
class User {
  final String id;
  final String name;
  final List<String> recipeIds; // ID-urile rețetelor create de acest utilizator
  final DateTime createdAt;

  /// Creează un nou utilizator
  ///
  /// [id] - Identificator unic pentru utilizator
  /// [name] - Numele afișat al utilizatorului
  /// [recipeIds] - Lista ID-urilor de rețete create de acest utilizator
  /// [createdAt] - Momentul în care a fost creat utilizatorul
  User({
    required this.id,
    required this.name,
    List<String>? recipeIds,
    DateTime? createdAt,
  }) : recipeIds = recipeIds ?? [],
       createdAt = createdAt ?? DateTime.now();

  /// Creează un utilizator din date JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      recipeIds: List<String>.from(json['recipeIds'] as List? ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
    );
  }

  /// Convertește acest utilizator în JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'recipeIds': recipeIds,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Creează o copie a acestui utilizator cu modificări opționale
  User copyWith({
    String? id,
    String? name,
    List<String>? recipeIds,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      recipeIds: recipeIds ?? this.recipeIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Adaugă un ID de rețetă la rețetele create de acest utilizator
  User addRecipeId(String recipeId) {
    if (!recipeIds.contains(recipeId)) {
      final newRecipeIds = List<String>.from(recipeIds)..add(recipeId);

      return copyWith(recipeIds: newRecipeIds);
    }
    return this;
  }

  /// Șterge un ID de rețetă din rețetele create de acest utilizator
  User removeRecipeId(String recipeId) {
    final newRecipeIds = List<String>.from(recipeIds)..removeWhere((id) => id == recipeId);

    return copyWith(recipeIds: newRecipeIds);
  }

  @override
  /// Întoarce o reprezentare textuală a obiectului.
  String toString() {
    return 'User(id: $id, name: $name, recipeIds: $recipeIds)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id && other.name == name && other.recipeIds == recipeIds;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ recipeIds.hashCode;
  }
}
