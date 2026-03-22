import 'package:cocktails/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../api/cocktail_api.dart';
import '../model/cocktail.dart';
import '../model/ingredient.dart';
import '../services/favorites.dart';

// Screen to display details of a cocktail

class CocktailDetailScreen extends StatefulWidget {
  final int cocktailId;
  final String cocktailName;
  final bool isFavoriteInitially;
  // Callback when favorite state is changed
  final Function(bool)? onFavoriteChanged;

  const CocktailDetailScreen({
    super.key,
    required this.cocktailId,
    required this.cocktailName,
    this.isFavoriteInitially = false,
    this.onFavoriteChanged,
  });

  @override
  State<CocktailDetailScreen> createState() => _CocktailDetailScreenState();
}

// State class with animations support which are controlled
// by AnimationController
class _CocktailDetailScreenState extends State<CocktailDetailScreen> 
  with SingleTickerProviderStateMixin{
  final CocktailApi _cocktailApi = CocktailApi();
  final Favorites _favoritesService = Favorites();
  late Future<Cocktail> _future;
  late bool _isFavorite;

  late AnimationController _controller;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    // Fetching coctail details
    _future = _cocktailApi.fetchCocktailDetails(widget.cocktailId);
    _isFavorite = widget.isFavoriteInitially;

    // Initializing Slide animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // From right to left
    _slide = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Start animation
    _controller.forward();
  }

  // Dispose animation controller when widget is removed
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Notify favorites service upon toggling favorite state
  Future<void> _toggleFavorite() async {
    setState(() => _isFavorite = !_isFavorite);
    await _favoritesService.toggleFavorite(widget.cocktailId);
    widget.onFavoriteChanged?.call(_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: FutureBuilder<Cocktail>(
        future: _future,
        builder: (context, snapshot) {
          // Loading when waiting for data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  title: Text(widget.cocktailName),
                  pinned: true,
                ),
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }
          // Error handling
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: Text(widget.cocktailName)),
              body: Center(child: Text('Error: ${snapshot.error}')),
            );
          }

          final cocktail = snapshot.data!;
          return CustomScrollView(
            slivers: [
              // Top bar with image and name
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(cocktail.name),
                  background: cocktail.imageUrl != null &&
                          cocktail.imageUrl!.isNotEmpty
                      ? Hero(
                          tag: 'cocktail-${cocktail.id}',
                          child: Image.network(
                            cocktail.imageUrl!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text('Error with loading image'),
                ),
                // Heart icon with animation
                actions: [
                  IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(_isFavorite),
                        color: _isFavorite ? Colors.red : Colors.white,
                        size: 28,
                      ),
                    ),
                    onPressed: _toggleFavorite,
                  ),
                ],
              ),
              // Cocktail details
              // Adapter to use non-sliver widgets in scrollable area
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Center(
                        child: Wrap(
                          spacing: 8,
                          children: [
                            cocktail.alcoholic?
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(20)
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.done, size: 18),
                                    Text(
                                      l10n.alcoholic,
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              )
                              :
                                Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(20)
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.close, size: 18),
                                    Text(
                                      l10n.nonAlcoholic,
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            if (cocktail.category != null &&
                                cocktail.category!.isNotEmpty)
                              Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(20)
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${l10n.category}: ${cocktail.category}',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(20)
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.local_bar, size: 15),
                                  Text(
                                    '${cocktail.glass}',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (cocktail.ingredients != null &&
                          cocktail.ingredients!.isNotEmpty) ... [
                        Text(
                          l10n.ingredients, 
                          style: TextStyle(
                            fontSize: 24
                          ),
                        ),
                        SlideTransition(
                          position: _slide,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: cocktail.ingredients!
                                .map((ing) => _Ingredient(ingredient: ing))
                                .toList(),
                          ),
                        ),
                      ],
                      if (cocktail.instructions != null &&
                          cocktail.instructions!.isNotEmpty) ...[
                        Text(
                          l10n.instructions, 
                          style: TextStyle(
                            fontSize: 24
                          ),
                        ),
                        Text(
                            cocktail.instructions!,
                          ),
                        const SizedBox(height: 32),
                      ],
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
}

// Ingredient with image, name and measure
class _Ingredient extends StatelessWidget {
  final Ingredient ingredient;

  const _Ingredient({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (ingredient.imageUrl != null && ingredient.imageUrl!.isNotEmpty)
          ClipRRect(
            child: Image.network(
              ingredient.imageUrl!,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
        if(ingredient.measure != null && ingredient.measure!.isNotEmpty)
          Text('${ingredient.measure} ${ingredient.name}'),
      ],
    );
  }
}