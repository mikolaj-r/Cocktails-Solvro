import 'package:cocktails/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../model/cocktail.dart';
import '../services/favorites.dart';
import 'cocktail_item.dart';
import 'details.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final Favorites _favoritesService = Favorites();

  Set<int> _favoriteIds = {};
  List<Cocktail> _cocktails = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final ids = await _favoritesService.loadFavorites();
      // Get full list of cocktails with their details
      final cocktails = await _favoritesService.loadCocktailsDetails();

      setState(() {
        _cocktails = cocktails;
        _favoriteIds = ids;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite(int id) async {
    await _favoritesService.toggleFavorite(id);
    final updatedIds = await _favoritesService.loadFavorites();

    // Load updated list after toggle
    setState(() {
      _favoriteIds = updatedIds;
      _cocktails = _cocktails.where((c) => updatedIds.contains(c.id)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites),
      ),
      body: _isLoading
          // Show Progress Indicator if page is loading
          ? const Center(child: CircularProgressIndicator())
          // When it's loaded, check if list is empty
          : _cocktails.isEmpty
            // If it is, show message
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.noFavorites,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )

            //Otherwise, show list of favorites
            : ListView.builder(
                itemCount: _cocktails.length,
                itemBuilder: (context, index) {
                  final cocktail = _cocktails[index];
                  return CocktailListItem(
                    cocktail: cocktail,
                    isFavorite: _favoriteIds.contains(cocktail.id),
                    onFavoriteToggle: () => _toggleFavorite(cocktail.id),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // After clicking on cocktail, show details screen
                          builder: (_) => CocktailDetailScreen(
                            cocktailId: cocktail.id,
                            cocktailName: cocktail.name,
                            isFavoriteInitially:
                                _favoriteIds.contains(cocktail.id),
                            //Update list even if user unclicks heart in details screen
                            onFavoriteChanged: (isFav) {
                              if (!isFav) {
                                setState(() {
                                  _favoriteIds.remove(cocktail.id);
                                  _cocktails.removeWhere(
                                      (c) => c.id == cocktail.id);
                                });
                              }
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
    );
  }
}