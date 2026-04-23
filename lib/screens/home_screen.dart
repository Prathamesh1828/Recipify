import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/recipe_bloc.dart';
import '../bloc/recipe_event.dart';
import '../bloc/recipe_state.dart';
import '../models/filters.dart';
import '../bloc/theme_cubit.dart';
import '../widgets/recipe_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_chips_widget.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/brand_logo.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  DietType _selectedDiet = DietType.any;
  String _selectedCuisine = ''; 
  CookingTime _selectedCookingTime = CookingTime.any;
  MealType _selectedMealType = MealType.any;

  void _triggerSearch() {
    context.read<RecipeBloc>().add(SearchRecipes(
          query: _searchController.text,
          dietType: _selectedDiet,
          cuisine: _selectedCuisine,
          cookingTime: _selectedCookingTime,
          mealType: _selectedMealType,
        ));
  }

  void _openFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FilterBottomSheet(
        initialDiet: _selectedDiet,
        initialCuisine: _selectedCuisine,
        initialCookingTime: _selectedCookingTime,
        initialMealType: _selectedMealType,
        onApply: (diet, cuisine, time, meal) {
          setState(() {
            _selectedDiet = diet;
            _selectedCuisine = cuisine;
            _selectedCookingTime = time;
            _selectedMealType = meal;
          });
          _triggerSearch();
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    return Scaffold(
      body: CustomScrollView(
        cacheExtent: 500,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            title: const BrandLogo(fontSize: 26, iconSize: 22),
            centerTitle: false,
            floating: true,
            snap: true,
            pinned: false,
            actions: [
              IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              ),
              IconButton(
                icon: const Icon(Icons.favorite),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  );
                },
              )
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: (query) {
                    context.read<RecipeBloc>().debouncedSearch(
                          query: query,
                          dietType: _selectedDiet,
                          cuisine: _selectedCuisine,
                          cookingTime: _selectedCookingTime,
                          mealType: _selectedMealType,
                        );
                  },
                  onSubmitted: _triggerSearch,
                  onFilterPressed: _openFilterBottomSheet,
                ),
                FilterChipsWidget(
                  selectedDiet: _selectedDiet,
                  selectedCuisine: _selectedCuisine,
                  selectedCookingTime: _selectedCookingTime,
                  selectedMealType: _selectedMealType,
                  onDietRemoved: (_) {
                    setState(() => _selectedDiet = DietType.any);
                    _triggerSearch();
                  },
                  onCuisineRemoved: (_) {
                    setState(() => _selectedCuisine = '');
                    _triggerSearch();
                  },
                  onTimeRemoved: (_) {
                    setState(() => _selectedCookingTime = CookingTime.any);
                    _triggerSearch();
                  },
                  onMealRemoved: (_) {
                    setState(() => _selectedMealType = MealType.any);
                    _triggerSearch();
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          BlocBuilder<RecipeBloc, RecipeState>(
            builder: (context, state) {
              if (state is RecipeLoading) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is RecipeError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 64, color: Colors.redAccent),
                          const SizedBox(height: 16),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            onPressed: _triggerSearch,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              } else if (state is RecipeLoaded) {
                if (state.recipes.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No recipes found.\nTry different filters or search term.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final recipe = state.recipes[index];
                        final isFavorite =
                            state.favorites.any((r) => r.id == recipe.id);
                        return RecipeCard(recipe: recipe, isFavorite: isFavorite);
                      },
                      childCount: state.recipes.length,
                    ),
                  ),
                );
              }
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('Start searching for recipes!')),
              );
            },
          ),
        ],
      ),
    );
  }
}
