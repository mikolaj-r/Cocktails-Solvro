// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get search => 'Search cocktails...';

  @override
  String get favorites => 'Favorites';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get about => 'About';

  @override
  String get alcoholic => 'Alcoholic';

  @override
  String get nonAlcoholic => 'Non-Alcoholic';

  @override
  String get category => 'Category';

  @override
  String get glassType => 'Glass Type';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get instructions => 'Instructions';

  @override
  String get noResults => 'No cocktails found.';

  @override
  String get errorLoading => 'Failed to load cocktails.';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortNameAZ => 'Name A–Z';

  @override
  String get sortNameZA => 'Name Z–A';

  @override
  String get noFavorites => 'No favorites found';

  @override
  String get aboutText =>
      'Flutter application that lets users browse cocktails fetched from API.\n\nCreated for the Solvro recruitment process.\nhttps://solvro.pwr.edu.pl';

  @override
  String get close => 'Close';

  @override
  String get filter => 'Filter';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get glass => 'Glass';

  @override
  String get all => 'All';
}
