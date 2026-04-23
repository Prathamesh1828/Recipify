import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class Ingredient extends Equatable {
  final String name;
  final double amount;
  final String unit;

  const Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
    );
  }

  @override
  List<Object?> get props => [name, amount, unit];
}

class Recipe extends Equatable {
  final int id;
  final String title;
  final String image;
  final String? instructions;
  final int? readyInMinutes;
  final int? servings;
  final List<Ingredient> ingredients;

  const Recipe({
    required this.id,
    required this.title,
    required this.image,
    this.instructions,
    this.readyInMinutes,
    this.servings,
    this.ingredients = const [],
  });

  /// Parse from Spoonacular search result (complexSearch)
  factory Recipe.fromSearchJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      image: json['image'] ?? '',
    );
  }

  /// Parse from Spoonacular detail endpoint (/recipes/{id}/information)
  factory Recipe.fromDetailJson(Map<String, dynamic> json) {
    final ingredientsList = <Ingredient>[];
    if (json['extendedIngredients'] != null) {
      for (final item in json['extendedIngredients'] as List) {
        ingredientsList.add(Ingredient.fromJson(item));
      }
    }

    // Build clean instructions from analyzedInstructions if available
    String? instructions;
    if (json['analyzedInstructions'] != null &&
        (json['analyzedInstructions'] as List).isNotEmpty) {
      final steps = json['analyzedInstructions'][0]['steps'] as List?;
      if (steps != null && steps.isNotEmpty) {
        instructions = steps
            .map((s) => 'Step ${s['number']}: ${s['step']}')
            .join('\n\n');
      }
    }

    // Fallback to raw instructions (may contain HTML)
    instructions ??= _stripHtml(json['instructions'] as String?);

    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      instructions: instructions,
      readyInMinutes: json['readyInMinutes'],
      servings: json['servings'],
      ingredients: ingredientsList,
    );
  }

  /// Strips basic HTML tags from a string
  static String? _stripHtml(String? html) {
    if (html == null || html.isEmpty) return null;
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  @override
  List<Object?> get props =>
      [id, title, image, instructions, readyInMinutes, servings, ingredients];
}

// ---------------------------------------------------------------------------
// Hive Adapters
// ---------------------------------------------------------------------------

class IngredientAdapter extends TypeAdapter<Ingredient> {
  @override
  final int typeId = 1;

  @override
  Ingredient read(BinaryReader reader) {
    return Ingredient(
      name: reader.read() as String,
      amount: reader.read() as double,
      unit: reader.read() as String,
    );
  }

  @override
  void write(BinaryWriter writer, Ingredient obj) {
    writer.write(obj.name);
    writer.write(obj.amount);
    writer.write(obj.unit);
  }
}

class RecipeAdapter extends TypeAdapter<Recipe> {
  @override
  final int typeId = 0;

  @override
  Recipe read(BinaryReader reader) {
    return Recipe(
      id: reader.read() as int,
      title: reader.read() as String,
      image: reader.read() as String,
      instructions: reader.read() as String?,
      readyInMinutes: reader.read() as int?,
      servings: reader.read() as int?,
      ingredients: (reader.read() as List).cast<Ingredient>(),
    );
  }

  @override
  void write(BinaryWriter writer, Recipe obj) {
    writer.write(obj.id);
    writer.write(obj.title);
    writer.write(obj.image);
    writer.write(obj.instructions);
    writer.write(obj.readyInMinutes);
    writer.write(obj.servings);
    writer.write(obj.ingredients);
  }
}
