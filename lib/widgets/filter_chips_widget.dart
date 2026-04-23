import 'package:flutter/material.dart';
import '../models/filters.dart';

class FilterChipsWidget extends StatelessWidget {
  final DietType selectedDiet;
  final String selectedCuisine;
  final CookingTime selectedCookingTime;
  final MealType selectedMealType;
  final Function(DietType) onDietRemoved;
  final Function(String) onCuisineRemoved;
  final Function(CookingTime) onTimeRemoved;
  final Function(MealType) onMealRemoved;

  const FilterChipsWidget({
    super.key,
    required this.selectedDiet,
    required this.selectedCuisine,
    required this.selectedCookingTime,
    required this.selectedMealType,
    required this.onDietRemoved,
    required this.onCuisineRemoved,
    required this.onTimeRemoved,
    required this.onMealRemoved,
  });

  @override
  Widget build(BuildContext context) {
    final filters = <Widget>[
      if (selectedDiet != DietType.any)
        InputChip(
          label: Text(selectedDiet.label),
          onDeleted: () => onDietRemoved(DietType.any),
        ),
      if (selectedCuisine.isNotEmpty)
        InputChip(
          label: Text(selectedCuisine),
          onDeleted: () => onCuisineRemoved(''),
        ),
      if (selectedCookingTime != CookingTime.any)
        InputChip(
          label: Text(selectedCookingTime.label),
          onDeleted: () => onTimeRemoved(CookingTime.any),
        ),
      if (selectedMealType != MealType.any)
        InputChip(
          label: Text(selectedMealType.label),
          onDeleted: () => onMealRemoved(MealType.any),
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: filters,
      ),
    );
  }
}
