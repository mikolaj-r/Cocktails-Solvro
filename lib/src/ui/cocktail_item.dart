import 'package:cocktails/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../model/cocktail.dart';

// Tile with basic cocktail information and image
// Used in home and favorites screens

class CocktailListItem extends StatelessWidget {
  final Cocktail cocktail;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const CocktailListItem({
    super.key,
    required this.cocktail,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          // Tiles with info about cocktails
          // Using IntrinsicHeight to correct bug with overflowing
          // on small phone screens
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Text content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cocktail.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 17,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Alcoholic status
                        Row(
                          children: [
                            Icon(
                              cocktail.alcoholic ? Icons.done : Icons.close,
                              size: 14,
                            ),
                            Flexible(
                              child: Text(
                                cocktail.alcoholic
                                    ? l10n.alcoholic
                                    : l10n.nonAlcoholic,
                                style: const TextStyle(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        // Category
                        if (cocktail.category != null &&
                            cocktail.category!.isNotEmpty)
                          Text(
                            cocktail.category!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        // Glass
                        if (cocktail.glass != null &&
                            cocktail.glass!.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.local_bar, size: 12),
                              Flexible(
                                child: Text(
                                  cocktail.glass!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        // Favorite button
                        GestureDetector(
                          onTap: onFavoriteToggle,
                          // Handling animation
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey(isFavorite),
                              color: isFavorite ? Colors.red : Colors.grey,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Image
                Hero(
                  tag: 'cocktail-${cocktail.id}',
                  child: ClipRRect(
                    child: cocktail.imageUrl != null &&
                            cocktail.imageUrl!.isNotEmpty
                        ? Image.network(
                            cocktail.imageUrl!,
                            width: 120,
                            fit: BoxFit.cover,
                          )
                        : const SizedBox(
                            width: 120,
                            child: Icon(Icons.close,
                                size: 40, color: Colors.grey),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}