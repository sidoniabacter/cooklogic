/// User model for CookLogic
///
/// Represents a user who can create and save recipes
class User {
  final String id;
  final String name;
  final List<String> recipeIds; // IDs of recipes this user created
  final DateTime createdAt;

  /// Creates a new User
  ///
  /// [id] - Unique identifier for the user
  /// [name] - Display name of the user
  /// [recipeIds] - List of recipe IDs created by this user
  /// [createdAt] - When the user was created
  User({
    required this.id,
    required this.name,
    List<String>? recipeIds,
    DateTime? createdAt,
  }) : recipeIds = recipeIds ?? [],
       createdAt = createdAt ?? DateTime.now();

  /// Creates a User from JSON data
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      recipeIds: List<String>.from(json['recipeIds'] as List? ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
    );
  }

  /// Converts this User to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'recipeIds': recipeIds,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Creates a copy of this User with optional changes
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

  /// Adds a recipe ID to this user's created recipes
  User addRecipeId(String recipeId) {
    if (!recipeIds.contains(recipeId)) {
      final newRecipeIds = List<String>.from(recipeIds)..add(recipeId);

      return copyWith(recipeIds: newRecipeIds);
    }
    return this;
  }

  /// Removes a recipe ID from this user's created recipes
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
