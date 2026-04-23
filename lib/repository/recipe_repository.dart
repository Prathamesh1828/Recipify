import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import '../models/recipe.dart';
import '../models/filters.dart';

class RecipeRepository {
  static const String _apiKey = 'f4722458d9354589b614ebeca624adfd';
  static const String _baseUrl = 'https://api.spoonacular.com';

  final Box<Recipe> _favoritesBox = Hive.box<Recipe>('favorites');

  // In-memory cache: search key → results
  final Map<String, List<Recipe>> _searchCache = {};

  // In-memory cache: detail id → full recipe
  final Map<int, Recipe> _detailCache = {};

  // -----------------------------------------------------------------------
  // Dynamic Query Builder
  // -----------------------------------------------------------------------

  /// Builds the complexSearch URI from the given filters.
  Uri _buildSearchUri({
    required String query,
    required DietType dietType,
    required String cuisine,
    required CookingTime cookingTime,
    required MealType mealType,
  }) {
    final params = <String, String>{
      'apiKey': _apiKey,
      'number': '20',
      'addRecipeInformation': 'true',
    };

    if (query.isNotEmpty) params['query'] = query;

    // Diet – only veg / vegan send the API param
    if (dietType.apiValue != null) {
      params['diet'] = dietType.apiValue!;
    }

    // Cuisine
    params['cuisine'] = cuisine.toLowerCase();

    // Cooking time
    if (cookingTime.apiValue != null) {
      params['maxReadyTime'] = cookingTime.apiValue.toString();
    }

    // Meal type
    if (mealType.apiValue != null) {
      params['type'] = mealType.apiValue!;
    }

    return Uri.parse('$_baseUrl/recipes/complexSearch')
        .replace(queryParameters: params);
  }

  // -----------------------------------------------------------------------
  // API Methods
  // -----------------------------------------------------------------------

  /// Search recipes with advanced filters.
  Future<List<Recipe>> fetchRecipes({
    String query = '',
    DietType dietType = DietType.any,
    String cuisine = 'Indian',
    CookingTime cookingTime = CookingTime.any,
    MealType mealType = MealType.any,
  }) async {
    final cacheKey =
        '${query}_${dietType.name}_${cuisine}_${cookingTime.name}_${mealType.name}';

    // Return cached results if available
    if (_searchCache.containsKey(cacheKey)) {
      return _applyLocalFilters(_searchCache[cacheKey]!, dietType);
    }

    final uri = _buildSearchUri(
      query: query,
      dietType: dietType,
      cuisine: cuisine,
      cookingTime: cookingTime,
      mealType: mealType,
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<Recipe> recipes = [];
      if (data['results'] != null) {
        recipes = (data['results'] as List)
            .map((json) => Recipe.fromSearchJson(json))
            .toList();
      }

      _searchCache[cacheKey] = recipes;
      return _applyLocalFilters(recipes, dietType);
    } else if (response.statusCode == 402) {
      throw Exception('API quota exceeded. Please try again later.');
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key.');
    } else {
      throw Exception('Failed to load recipes (${response.statusCode})');
    }
  }

  /// Local post-filtering for Non-Veg diet type.
  List<Recipe> _applyLocalFilters(List<Recipe> recipes, DietType dietType) {
    if (dietType != DietType.nonVeg) return recipes;

    // Keep only recipes whose title or ingredients contain non-veg keywords.
    // Since complexSearch results may not always have full ingredient lists,
    // we also check the title.
    return recipes.where((recipe) {
      final ingredientNames =
          recipe.ingredients.map((i) => i.name).toList();
      // Also add the title for keyword matching when ingredients aren't loaded
      ingredientNames.add(recipe.title);
      return isNonVeg(ingredientNames);
    }).toList();
  }

  /// Get full recipe details by id.
  Future<Recipe> getRecipeDetail(int id) async {
    if (_detailCache.containsKey(id)) {
      return _detailCache[id]!;
    }

    final uri = Uri.parse(
      '$_baseUrl/recipes/$id/information?apiKey=$_apiKey',
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final recipe = Recipe.fromDetailJson(data);
      _detailCache[id] = recipe;
      return recipe;
    } else if (response.statusCode == 402) {
      throw Exception('API quota exceeded. Please try again later.');
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key.');
    } else {
      throw Exception('Failed to load recipe detail (${response.statusCode})');
    }
  }

  // -----------------------------------------------------------------------
  // Favorites (Hive)
  // -----------------------------------------------------------------------

  List<Recipe> getFavorites() {
    return _favoritesBox.values.toList();
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    final key = recipe.id.toString();
    if (_favoritesBox.containsKey(key)) {
      await _favoritesBox.delete(key);
    } else {
      await _favoritesBox.put(key, recipe);
    }
  }

  bool isFavorite(int id) {
    return _favoritesBox.containsKey(id.toString());
  }
}
