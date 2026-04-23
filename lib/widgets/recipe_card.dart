import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../bloc/recipe_bloc.dart';
import '../bloc/recipe_event.dart';
import '../screens/detail_screen.dart';
import '../utils/youtube_helper.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final bool isFavorite;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(recipe: recipe)),
        );
      },
      child: Card(
        // Modernized Card Styling set in ThemeData, margin here overrides:
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: recipe.image,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 180,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 180,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: Icon(Icons.restaurant, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
                    child: IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: Colors.redAccent,
                      ),
                      onPressed: () {
                        context.read<RecipeBloc>().add(ToggleFavorite(recipe));
                      },
                    ),
                  ),
                ),
                // YouTube mini-play icon
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Material(
                    color: Colors.red.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => openYoutube(recipe.title, context),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.play_arrow, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Metadata Row
                  Row(
                    children: [
                      // Time
                      if (recipe.readyInMinutes != null) ...[
                        Icon(Icons.timer_outlined,
                            size: 16,
                            color: Theme.of(context).colorScheme.secondary),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.readyInMinutes} min',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      // Servings
                      if (recipe.servings != null) ...[
                        Icon(Icons.people_outline,
                            size: 16,
                            color: Theme.of(context).colorScheme.secondary),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe.servings} servings',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
