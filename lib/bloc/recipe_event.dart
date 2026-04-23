import 'package:equatable/equatable.dart';
import '../models/recipe.dart';
import '../models/filters.dart';

abstract class RecipeEvent extends Equatable {
  const RecipeEvent();

  @override
  List<Object?> get props => [];
}

class SearchRecipes extends RecipeEvent {
  final String query;
  final DietType dietType;
  final String cuisine;
  final CookingTime cookingTime;
  final MealType mealType;

  const SearchRecipes({
    this.query = '',
    this.dietType = DietType.any,
    this.cuisine = 'Indian',
    this.cookingTime = CookingTime.any,
    this.mealType = MealType.any,
  });

  @override
  List<Object?> get props => [query, dietType, cuisine, cookingTime, mealType];
}

class LoadFavorites extends RecipeEvent {}

class ToggleFavorite extends RecipeEvent {
  final Recipe recipe;

  const ToggleFavorite(this.recipe);

  @override
  List<Object?> get props => [recipe];
}
