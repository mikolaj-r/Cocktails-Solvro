import 'package:flutter/material.dart';
import '../model/cocktail.dart';

// Tile with cocktail used on tablet screens

class CocktailListItemTablet extends StatelessWidget {
  final Cocktail cocktail;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const CocktailListItemTablet({
    super.key,
    required this.cocktail,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image takes all available vertical space above the info row
            Expanded(
              child: Hero(
                tag: 'cocktail-${cocktail.id}',
                child: cocktail.imageUrl != null && cocktail.imageUrl!.isNotEmpty
                    ? Image.network(
                        cocktail.imageUrl!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : const SizedBox(
                        width: 120,
                        child: Icon(Icons.close,
                            size: 40, color: Colors.grey),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cocktail.name,
                        ),
                        if (cocktail.category != null && cocktail.category!.isNotEmpty)
                          Text(cocktail.category!),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onFavoriteToggle,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: isFavorite ? Colors.red : Colors.grey,
                        size: 22,
                      ),
                    ),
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