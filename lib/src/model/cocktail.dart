import 'ingredient.dart';

// Model from Cocktail object scheme
// It's using Ingredient model and then it is
// passed on as one Cocktail with
// ingredients to api/cocktail_api.dart

class Cocktail {
  final int id;
  final String name;
  final String? instructions;
  final bool alcoholic;
  final String? category;
  final String? glass;
  final String? imageUrl;
  final List<Ingredient>? ingredients;

  const Cocktail({
    required this.id,
    required this.name,
    this.instructions,
    required this.alcoholic,
    this.category,
    this.glass,
    this.imageUrl,
    this.ingredients,
  });

  // Creating Cocktail JSON object
  factory Cocktail.fromJson(Map<String, dynamic> json) {
    final ingredientsList = json['ingredients'] as List<dynamic>?;
    final parsedIngredients = ingredientsList
      ?.map((i) => Ingredient.fromJson(i as Map<String, dynamic>)).toList();

    return Cocktail(
      id: json['id'],
      name: json['name'],
      instructions: json['instructions'],
      alcoholic: json['alcoholic'],
      category: json['category'],
      glass: json['glass'],
      imageUrl: json['imageUrl'],
      ingredients: parsedIngredients,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'instructions': instructions,
      'alcoholic': alcoholic,
      'category': category,
      'glass': glass,
      'imageUrl': imageUrl,
      'ingredients': ingredients?.map((i) => i.toMap()).toList(),
    };
  }
}