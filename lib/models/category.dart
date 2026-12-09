// A Category is one group of meals, for example "Seafood" or "Dessert".
// The data comes from: https://www.themealdb.com/api/json/v1/1/categories.php
class Category {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  // Normal constructor: creates a Category from four values.
  Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  // Factory constructor: creates a Category from JSON data (a Map).
  // `?? ''` means: if the value is null, use an empty text instead.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory'] ?? '',
      name: json['strCategory'] ?? '',
      imageUrl: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
