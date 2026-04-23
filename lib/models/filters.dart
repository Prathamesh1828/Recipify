// Filter enums and constants for recipe search.

enum DietType { any, veg, vegan, nonVeg }

enum MealType { any, breakfast, lunch, snack, dessert }

enum CookingTime { any, under15, under30, under60 }

// ── Display labels ──────────────────────────────────────────────────────────

extension DietTypeLabel on DietType {
  String get label {
    switch (this) {
      case DietType.any:
        return 'All';
      case DietType.veg:
        return 'Veg';
      case DietType.vegan:
        return 'Vegan';
      case DietType.nonVeg:
        return 'Non-Veg';
    }
  }

  /// Returns the Spoonacular `diet` parameter value, or null if none needed.
  String? get apiValue {
    switch (this) {
      case DietType.veg:
        return 'vegetarian';
      case DietType.vegan:
        return 'vegan';
      default:
        return null;
    }
  }
}

extension MealTypeLabel on MealType {
  String get label {
    switch (this) {
      case MealType.any:
        return 'All';
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.snack:
        return 'Snacks';
      case MealType.dessert:
        return 'Dessert';
    }
  }

  /// Returns the Spoonacular `type` parameter value, or null.
  String? get apiValue {
    switch (this) {
      case MealType.any:
        return null;
      case MealType.breakfast:
        return 'breakfast';
      case MealType.lunch:
        return 'main course';
      case MealType.snack:
        return 'snack';
      case MealType.dessert:
        return 'dessert';
    }
  }
}

extension CookingTimeLabel on CookingTime {
  String get label {
    switch (this) {
      case CookingTime.any:
        return 'Any';
      case CookingTime.under15:
        return '< 15 min';
      case CookingTime.under30:
        return '< 30 min';
      case CookingTime.under60:
        return '< 60 min';
    }
  }

  /// Returns the Spoonacular `maxReadyTime` parameter value, or null.
  int? get apiValue {
    switch (this) {
      case CookingTime.any:
        return null;
      case CookingTime.under15:
        return 15;
      case CookingTime.under30:
        return 30;
      case CookingTime.under60:
        return 60;
    }
  }
}

// ── Cuisine options ─────────────────────────────────────────────────────────

const List<String> availableCuisines = [
  'Indian',
  'Chinese',
  'Italian',
  'Mexican',
];

// ── Non-veg ingredient keywords ─────────────────────────────────────────────

const List<String> nonVegKeywords = [
  'chicken',
  'egg',
  'fish',
  'mutton',
  'beef',
  'pork',
  'shrimp',
  'prawn',
  'lamb',
  'bacon',
  'turkey',
  'salmon',
  'tuna',
  'crab',
  'lobster',
];

/// Returns true if the recipe contains any non-veg ingredient.
bool isNonVeg(List<String> ingredientNames) {
  for (final name in ingredientNames) {
    final lower = name.toLowerCase();
    for (final keyword in nonVegKeywords) {
      if (lower.contains(keyword)) return true;
    }
  }
  return false;
}
