// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get search => 'Szukaj koktajli...';

  @override
  String get favorites => 'Ulubione';

  @override
  String get chooseLanguage => 'Wybierz język';

  @override
  String get lightTheme => 'Jasny motyw';

  @override
  String get darkTheme => 'Ciemny motyw';

  @override
  String get about => 'O aplikacji';

  @override
  String get alcoholic => 'Alkoholowy';

  @override
  String get nonAlcoholic => 'Bezalkoholowy';

  @override
  String get category => 'Kategoria';

  @override
  String get glassType => 'Rodzaj szklanki';

  @override
  String get ingredients => 'Składniki';

  @override
  String get instructions => 'Instrukcja';

  @override
  String get noResults => 'Nie znaleziono koktajli.';

  @override
  String get errorLoading => 'Błąd ładowania koktajli.';

  @override
  String get sortBy => 'Sortuj według';

  @override
  String get sortNameAZ => 'Nazwa A–Z';

  @override
  String get sortNameZA => 'Nazwa Z–A';

  @override
  String get noFavorites => 'Brak zapisanych koktajli';

  @override
  String get aboutText =>
      'Aplikacja stworzona za pomocą Fluttera, która pozwala użytkownikom przeglądać koktajle pobrane z API.\n\nStworzone w celu rekrutacji do Solvro.\nhttps://solvro.pwr.edu.pl';

  @override
  String get close => 'Zamknij';

  @override
  String get filter => 'Filtruj';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get glass => 'Szklanka';

  @override
  String get all => 'Wszystkie';
}
