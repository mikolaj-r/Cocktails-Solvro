import '../model/cocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/cocktail_api.dart';

// Save favorite cocktails using shared_preferences package
// It saves simple data in persistent storage on device

class Favorites {
  // Key for shared_preferences
  static const String _key = 'favorites';
  final CocktailApi _api = CocktailApi();

  Future<Set<int>> loadFavorites() async {
    final savedPreferences = await SharedPreferences.getInstance();
    // Get String values
    final favorites = savedPreferences.getStringList(_key);
    if (favorites == null) return {};
    // Parse loaded data to int and return as set
    return favorites.map(int.parse).toSet();
  }

  Future<void> saveFavorites(Set<int> ids) async {
    final preferences = await SharedPreferences.getInstance();
    // Change set to list of strings so it can be handled by shared_preferences
    await preferences.setStringList(_key, ids.map((id) => id.toString()).toList());
  }

  // Add to or remove from favorites
  Future<void> toggleFavorite(int id) async {
    // Load saved favorites
    final favorites = await loadFavorites();
    // Toggle state (remove or add to set)
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    // returning new list handled by saveFavorites
    await saveFavorites(favorites);
  }


  // This handles getting details about favorite cocktails
  Future<List<Cocktail>> loadCocktailsDetails() async {
    final ids = await loadFavorites();
    if (ids.isEmpty) return [];
    return Future.wait(ids.map((id) => _api.fetchCocktailDetails(id)));
  }
}