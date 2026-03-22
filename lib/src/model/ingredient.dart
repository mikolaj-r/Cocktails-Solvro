// Model from Ingredient object scheme

class Ingredient {
  final int id;
  final String name;
  final String? description;
  final bool? alcohol;
  final String? type;
  final double? percentage;
  final String? imageUrl;
  final String? measure;

  const Ingredient({
    required this.id,
    required this.name,
    this.description,
    this.alcohol,
    this.type,
    this.percentage,
    this.imageUrl,
    this.measure,
  });

  // Creating Cocktail JSON object
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      alcohol: json['alcohol'],
      type: json['type'],
      percentage: (json['percentage']),
      imageUrl: json['imageUrl'],
      measure: json['measure'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'alcohol': alcohol,
      'type': type,
      'percentage': percentage,
      'imageUrl': imageUrl,
      'measure': measure,
    };
  }
}