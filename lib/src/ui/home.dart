import 'dart:async';
import 'package:cocktails/l10n/app_localizations.dart';

import 'favorites.dart';
import 'package:flutter/material.dart';
import '../api/cocktail_api.dart';
import '../model/cocktail.dart';
import '../services/favorites.dart';
import 'drawer.dart';
import 'cocktail_item.dart';
import 'cocktail_item_tablet.dart';
import 'filter.dart';
import 'details.dart';

const double _tabletSize = 600.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CocktailApi _api = CocktailApi();
  final Favorites _favoritesService = Favorites();

  final List<Cocktail> _allFetched = [];
  List<Cocktail> _displayed = [];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  // Scaffold key for drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Pagination
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;

  String _currentSearch = '';

  // Filters
  bool? _alcoholFilter;
  String? _selectedCategory;
  String? _selectedGlass;
  SortOptions _sortOption = SortOptions.nameAZ;

  Set<int> _favoriteCocktailIds = {};

  // Timer during search input
  Timer? _debounce;
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    // Fetch first page
    _fetchNextPage();
    // Listening for scrolling for Infinite Scroll
    _scrollController.addListener(_onScroll);

    // Debouncing
    _searchController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();

      _debounce = Timer(const Duration(milliseconds: 500), () {
        final searchWord = _searchController.text.trim();
        // Only triggers if value changed
        if (_currentSearch != searchWord) {
          _currentSearch = searchWord;
          _hardReset();
        }
      });

      // Rebuild UI
      setState(() {});
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Using built-in API sorting
  String _mapSortToApi() {
    switch (_sortOption) {
      case SortOptions.nameAZ:
        return '+name';
      case SortOptions.nameZA:
        return '-name';
    }
  }

  void _onScroll() {
    final pos = _scrollController.position;
    // If near bottom, fetch next page
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      _fetchNextPage();
    }
  }

  // Load from storage
  Future<void> _loadFavorites() async {
    final ids = await _favoritesService.loadFavorites();
    if (mounted) setState(() => _favoriteCocktailIds = ids);
  }

  void _toggleFavorite(int id) {
    setState(() {
      if (_favoriteCocktailIds.contains(id)) {
        _favoriteCocktailIds.remove(id);
      } else {
        _favoriteCocktailIds.add(id);
      }
    });
    // Save updated set
    _favoritesService.saveFavorites(_favoriteCocktailIds);
  }

  // API calls
  Future<void> _fetchNextPage() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final page = await _api.fetchCocktails(
        name: _currentSearch.isEmpty ? null : _currentSearch,
        category: _selectedCategory,
        glass: _selectedGlass,
        alcoholic: _alcoholFilter,
        sort: _mapSortToApi(),
        page: _currentPage,
      );

      if (!mounted) return;

      // Add new data
      _allFetched.addAll(page);
      _currentPage++;

      // Check if more data exists
      _hasMore = page.length == 25;

      setState(() {
        _displayed = List.from(_allFetched);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError();
    }
  }

  // Clears fetched data
  // Used for example during searching
  void _hardReset() {
    setState(() {
      _allFetched.clear();
      _displayed.clear();
      _currentPage = 1;
      _hasMore = true;
      _isLoading = false;
    });

    _fetchNextPage();
  }

  // Handling filters
  void _onFiltersApplied({
    required bool? alcoholFilter,
    required String? selectedCategory,
    required String? selectedGlass,
    required SortOptions sortOption,
  }) {
    _alcoholFilter = alcoholFilter;
    _selectedCategory = selectedCategory;
    _selectedGlass = selectedGlass;
    _sortOption = sortOption;

    _hardReset();
  }

  // When there is error during fetching data
  void _showError() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.errorLoading),
        action: SnackBarAction(label: 'Retry', onPressed: _fetchNextPage),
      ),
    );
  }

  void _toggleSearchBar() {
    setState(() => _isSearchVisible = !_isSearchVisible);

    // Reset search when closing
    if (!_isSearchVisible) {
      _searchController.clear();

      if (_currentSearch.isNotEmpty) {
        _currentSearch = '';
        _hardReset();
      }
    }
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => FilterSort(
        alcoholFilter: _alcoholFilter,
        selectedCategory: _selectedCategory,
        selectedGlass: _selectedGlass,
        sortOption: _sortOption,
        onApply: _onFiltersApplied,
      ),
    );
  }

  // Navigate to favorites
  // When user comes back to home, favorites will load again
  // (In case if he changes favorites set in favorites screen)
  void _openFavorites() {
    Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const FavoritesScreen()))
    .then((_) => _loadFavorites());
  }

  // Open details screen
  void _navigateToDetail(Cocktail cocktail) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CocktailDetailScreen(
          cocktailId: cocktail.id,
          cocktailName: cocktail.name,
          isFavoriteInitially: _favoriteCocktailIds.contains(cocktail.id),

          // Callback when favorite changes on details screen
          onFavoriteChanged: (isFav) {
            setState(() {
              if (isFav) {
                _favoriteCocktailIds.add(cocktail.id);
              } else {
                _favoriteCocktailIds.remove(cocktail.id);
              }
            });
            _favoritesService.saveFavorites(_favoriteCocktailIds);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.of(context).size.width >= _tabletSize;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: SideDrawer(onFavoritesTap: _openFavorites),
      body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Top bar with searching, filtering and menu
            SliverAppBar(
              floating: true,
              title: _isSearchVisible
                  ? TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey,
                        prefixIcon: const Icon(Icons.search, color: Colors.white),
                      ),
                    )
                  : const Text("Cocktails"),
              // Handling buttons in top bar
              actions: [
                IconButton(
                  icon: const Icon(Icons.tune),
                  onPressed: _openFilters,
                ),
                IconButton(
                  icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                  onPressed: _toggleSearchBar,
                ),
                IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),

            // Loading indicator
            if (_displayed.isEmpty && _isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            // No results
            else if (_displayed.isEmpty)
              SliverFillRemaining(
                child: Center(child: Text(l10n.noResults)),
              )
            // Screen for phones
            else if (!isTablet)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= _displayed.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return CocktailListItem(
                      cocktail: _displayed[index],
                      isFavorite: _favoriteCocktailIds.contains(_displayed[index].id),
                      onTap: () => _navigateToDetail(_displayed[index]),
                      onFavoriteToggle: () => _toggleFavorite(_displayed[index].id),
                    );
                  },
                  childCount: _displayed.length + (_hasMore ? 1 : 0),
                ),
              )
            // Screen for tablets
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _displayed.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                      return CocktailListItemTablet(
                        cocktail: _displayed[index],
                        isFavorite: _favoriteCocktailIds.contains(_displayed[index].id),
                        onTap: () => _navigateToDetail(_displayed[index]),
                        onFavoriteToggle: () => _toggleFavorite(_displayed[index].id),
                      );
                    },
                    childCount: _displayed.length + (_hasMore ? 1 : 0),
                  ),
                ),
              ),
          ],
        ),
      );
  }
}