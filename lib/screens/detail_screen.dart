import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../repository/recipe_repository.dart';
import '../utils/youtube_helper.dart';

class DetailScreen extends StatefulWidget {
  final Recipe recipe;

  const DetailScreen({super.key, required this.recipe});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Recipe> _recipeDetailFuture;

  @override
  void initState() {
    super.initState();
    _recipeDetailFuture =
        context.read<RecipeRepository>().getRecipeDetail(widget.recipe.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Recipe>(
        future: _recipeDetailFuture,
        builder: (context, snapshot) {
          final recipe = snapshot.hasData ? snapshot.data! : widget.recipe;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            cacheExtent: 500,
            slivers: [
              // ── Hero Image ──────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    recipe.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: CachedNetworkImage(
                    imageUrl: recipe.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        const Center(child: Icon(Icons.error)),
                  ),
                ),
              ),

              // ── Body ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Cooking time & servings chips ──
                      if (recipe.readyInMinutes != null ||
                          recipe.servings != null)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (recipe.readyInMinutes != null)
                              Chip(
                                avatar: const Icon(Icons.timer_outlined,
                                    size: 18),
                                label: Text('${recipe.readyInMinutes} min'),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                              ),
                            if (recipe.servings != null)
                              Chip(
                                avatar: const Icon(Icons.people_outline,
                                    size: 18),
                                label: Text('${recipe.servings} servings'),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                              ),
                          ],
                        ),

                      // ── Loading indicator while detail loads ──
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48.0),
                          child:
                              Center(child: CircularProgressIndicator()),
                        ),

                      // ── Error state ──
                      if (snapshot.hasError)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(
                            child: Text(
                              'Failed to load details.\n${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                          ),
                        ),

                      // ── Ingredients ──
                      if (recipe.ingredients.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Ingredients',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ...recipe.ingredients.map(
                          (ing) => Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ',
                                    style: TextStyle(fontSize: 16)),
                                Expanded(
                                  child: Text(
                                    '${_formatAmount(ing.amount)} ${ing.unit} ${ing.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      // ── Instructions ──
                      const SizedBox(height: 24),
                      Text(
                        'Instructions',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (snapshot.connectionState != ConnectionState.waiting)
                        Text(
                          recipe.instructions ??
                              'No instructions available for this recipe.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(height: 1.6),
                        ),

                      // ── Watch on YouTube ──
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          icon: const Icon(Icons.play_circle_outline),
                          label: const Text('Watch Recipe Video'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            openYoutube(recipe.title, context);
                          },
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Format amount: show as int if it's a whole number, else 1 decimal
  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(1);
  }
}
