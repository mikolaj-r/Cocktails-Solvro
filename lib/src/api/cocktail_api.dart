import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/cocktail.dart';

class CocktailApi {
  // TTL Cache with 2 minutes duration
  static const Duration _ttl = Duration(minutes: 2);

  // Cache for home screen with list of cocktails
  static final Map<String, ({List<Cocktail> data, DateTime cachedAt})> _homeCache = {};
  // Cache for details of one cocktail
  static final Map<int, ({Cocktail data, DateTime cachedAt})> detailsCache = {};

  // Building unique cache key
  String _buildCacheKey(
    String? name,
    String? category,
    String? glass,
    bool? alcoholic,
    String sort,
    int page,
    int perPage,
  ) {
    return '${name ?? ''}_${category ?? ''}_${glass ?? ''}_${alcoholic ?? ''}_${sort}_${page}_$perPage';
  }

  // Checking if cache entry has been created more than 2 minutes ago
  bool isNotExpired(DateTime cachedAt) =>
      DateTime.now().difference(cachedAt) < _ttl;

  // Clearing up cache
  // Old entries won't take up space
  void clearCache() {
    _homeCache.removeWhere((key, value) => !isNotExpired(value.cachedAt));
    detailsCache.removeWhere((key, value) => !isNotExpired(value.cachedAt));
  }

  // Cleanup cache after 100 records
  void _cleanupAfter100() {
    final total = _homeCache.length + detailsCache.length;
    if (total >= 100) clearCache();
  }

  Future<List<Cocktail>> fetchCocktails({
    String? name,
    String? category,
    String? glass,
    bool? alcoholic,
    required String sort,
    int page = 1,
    int perPage = 25,
  }) async {
    _cleanupAfter100();

    final key = _buildCacheKey(
      name,
      category,
      glass,
      alcoholic,
      sort,
      page,
      perPage,
    );

    final cached = _homeCache[key];

    // Instead of creating http request, return data from cache
    if (cached != null && isNotExpired(cached.cachedAt)) {
      return cached.data;
    }

    // Build query parameters
    final query = <String, String>{
      'page': page.toString(),
      'perPage': perPage.toString(),
      'sort': sort,
    };

    if (name != null && name.isNotEmpty) {
      query['name'] = '%$name%';
    }
    if (category != null) {
      query['category'] = category;
    }

    if (glass != null) {
      query['glass'] = glass;
    }

    if (alcoholic != null) {
      query['alcoholic'] = alcoholic.toString();
    }

    final uri = Uri.https(
      'cocktails.solvro.pl',
      '/api/v1/cocktails',
      query
    );

    return _fetchFromNetwork(uri, key);
  }

  // HTTP GET request for home screen
  Future<List<Cocktail>> _fetchFromNetwork(Uri uri, String key) async {
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic> jsonList = jsonResponse['data'];

      final cocktails =
          jsonList.map((n) => Cocktail.fromJson(n)).toList();

      _homeCache[key] = (data: cocktails, cachedAt: DateTime.now());
      return cocktails;
    } else {
      throw Exception('Failed: ${response.statusCode}');
    }
  }

  
  Future<Cocktail> fetchCocktailDetails(int id) async {
    _cleanupAfter100();

    final cached = detailsCache[id];
    if (cached != null && isNotExpired(cached.cachedAt)) {
      return cached.data;
    }

    final uri = Uri.https(
      'cocktails.solvro.pl',
      '/api/v1/cocktails/$id',
    );

    return _fetchDetails(uri, id);
  }

  // HTTP GET request for details screen
  Future<Cocktail> _fetchDetails(Uri uri, int id) async {
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final cocktail = Cocktail.fromJson(jsonResponse['data']);

      detailsCache[id] = (data: cocktail, cachedAt: DateTime.now());
      return cocktail;
    } else {
      throw Exception('Failed details');
    }
  }
}