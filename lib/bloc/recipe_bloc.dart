import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/filters.dart';
import '../repository/recipe_repository.dart';
import 'recipe_event.dart';
import 'recipe_state.dart';

class RecipeBloc extends Bloc<RecipeEvent, RecipeState> {
  final RecipeRepository repository;

  Timer? _debounce;

  // Keep track of the latest filters so debounced search can use them

  DietType _lastDiet = DietType.any;
  String _lastCuisine = 'Indian';
  CookingTime _lastCookingTime = CookingTime.any;
  MealType _lastMealType = MealType.any;

  RecipeBloc({required this.repository}) : super(RecipeInitial()) {
    on<SearchRecipes>(_onSearchRecipes);
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onSearchRecipes(
      SearchRecipes event, Emitter<RecipeState> emit) async {
    // Store latest filters
    _lastDiet = event.dietType;
    _lastCuisine = event.cuisine;
    _lastCookingTime = event.cookingTime;
    _lastMealType = event.mealType;

    emit(RecipeLoading());
    try {
      final recipes = await repository.fetchRecipes(
        query: event.query,
        dietType: event.dietType,
        cuisine: event.cuisine,
        cookingTime: event.cookingTime,
        mealType: event.mealType,
      );
      
      final shuffledRecipes = recipes.toList()..shuffle();
      
      final favorites = repository.getFavorites();
      emit(RecipeLoaded(shuffledRecipes, favorites));
    } catch (e) {
      emit(RecipeError(e.toString()));
    }
  }

  void _onLoadFavorites(LoadFavorites event, Emitter<RecipeState> emit) {
    if (state is RecipeLoaded) {
      final currentRecipes = (state as RecipeLoaded).recipes;
      emit(RecipeLoaded(currentRecipes, repository.getFavorites()));
    } else {
      emit(RecipeLoaded(const [], repository.getFavorites()));
    }
  }

  Future<void> _onToggleFavorite(
      ToggleFavorite event, Emitter<RecipeState> emit) async {
    await repository.toggleFavorite(event.recipe);
    add(LoadFavorites());
  }

  /// Debounced search helper – uses current filter state.
  void debouncedSearch({
    required String query,
    DietType? dietType,
    String? cuisine,
    CookingTime? cookingTime,
    MealType? mealType,
  }) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      add(SearchRecipes(
        query: query,
        dietType: dietType ?? _lastDiet,
        cuisine: cuisine ?? _lastCuisine,
        cookingTime: cookingTime ?? _lastCookingTime,
        mealType: mealType ?? _lastMealType,
      ));
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}