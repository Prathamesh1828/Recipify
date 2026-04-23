import 'package:flutter/material.dart';
import '../models/filters.dart';

class FilterBottomSheet extends StatefulWidget {
  final DietType initialDiet;
  final String initialCuisine;
  final CookingTime initialCookingTime;
  final MealType initialMealType;
  final Function(DietType, String, CookingTime, MealType) onApply;

  const FilterBottomSheet({
    super.key,
    required this.initialDiet,
    required this.initialCuisine,
    required this.initialCookingTime,
    required this.initialMealType,
    required this.onApply,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late DietType _diet;
  late String _cuisine;
  late CookingTime _time;
  late MealType _meal;

  @override
  void initState() {
    super.initState();
    _diet = widget.initialDiet;
    _cuisine = widget.initialCuisine;
    _time = widget.initialCookingTime;
    _meal = widget.initialMealType;
  }

  void _clearFilters() {
    setState(() {
      _diet = DietType.any;
      _cuisine = ''; // None required
      _time = CookingTime.any;
      _meal = MealType.any;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      // Use SafeArea logic
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Diet',
              children: DietType.values.map((d) => ChoiceChip(
                    label: Text(d.label),
                    selected: _diet == d,
                    onSelected: (_) => setState(() => _diet = d),
                  )).toList(),
            ),
            _buildSection(
              title: 'Cuisine',
              children: [
                ChoiceChip(
                  label: const Text('All'), 
                  selected: _cuisine.isEmpty,
                  onSelected: (_) => setState(() => _cuisine = ''),
                ),
                ...availableCuisines.map((c) => ChoiceChip(
                    label: Text(c),
                    selected: _cuisine == c,
                    onSelected: (_) => setState(() => _cuisine = c),
                  )),
              ]
            ),
            _buildSection(
              title: 'Cooking Time',
              children: CookingTime.values.map((t) => ChoiceChip(
                    label: Text(t.label),
                    selected: _time == t,
                    onSelected: (_) => setState(() => _time = t),
                  )).toList(),
            ),
            _buildSection(
              title: 'Meal Type',
              children: MealType.values.map((m) => ChoiceChip(
                    label: Text(m.label),
                    selected: _meal == m,
                    onSelected: (_) => setState(() => _meal = m),
                  )).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () {
                  widget.onApply(_diet, _cuisine, _time, _meal);
                  Navigator.pop(context);
                },
                child: const Text('Apply Filters'),
              ),
            ),
            // Padding for bottom safely
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}
