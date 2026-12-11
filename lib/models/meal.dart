// A Meal is one recipe, for example "Teriyaki Chicken Casserole".
//
// The API sends meals in two sizes:
// - filter.php (meal list) sends only id, name and image.
// - lookup.php and search.php (full recipe) send everything.
// So category, area, instructions and ingredients can be missing.
// When they are missing we store an empty text or an empty list.
class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // The API does not send ingredients as a list.
    // It sends 20 separate fields: strIngredient1 ... strIngredient20,
    // and the amounts in strMeasure1 ... strMeasure20.
    // We loop from 1 to 20 and keep only the ones that are not empty.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        // Example result: "3/4 cup soy sauce"
        ingredients.add('${measure ?? ''} $name'.trim());
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      // Some meals have no strArea, so then we use strCountry instead.
      area: json['strArea'] ?? json['strCountry'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredients,
    );
  }

  // The opposite of fromJson: turns a Meal into JSON data (a Map).
  // We use it to save a favorite on the phone.
  // A list row only needs these three values. The full recipe is
  // downloaded again when the user opens the meal.
  Map<String, dynamic> toJson() {
    return {'idMeal': id, 'strMeal': name, 'strMealThumb': imageUrl};
  }
}
