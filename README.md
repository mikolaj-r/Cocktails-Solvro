# Cocktails-Solvro

| | | |
|---|---|---|
| ![](images/home.png) | ![](images/details.png) | ![](images/drawer.png) |

| | |
|---|---|
| ![](images/filter.png) | ![](images/light.png) |

## Table of Contents

- [About](#About)
- [Dependencies](#Dependencies)
- [File structure](#File-structure)
- [Functions](#Functions)

## About
Flutter application that lets users browse cocktails fetched from API.
Created for the Solvro recruitment process.
https://solvro.pwr.edu.pl

It uses Cocktail API provided by Solvro (https://cocktails.solvro.pl/).

Users can search, filter, sort, and save their favorite cocktails. 
The app supports both light and dark themes and is available in English and Polish.
Works on phones and tablets.

## Dependencies

- `flutter` - an open-source framework for building multi-platform applications
- `http` - library for making HTTP requests
- `shared_preferences` - persistent storage for simple data (used for favorites functionality)
- `flutter_localizations` - Flutter's built-in localization support
- `intl` - internationalization and localization facilities

---

## File Structure

```
lib/
├── l10n/					# Files related to localizations
├── src/
│   ├── api/
│   │   └── cocktail_api.dart       	# HTTP client
│   ├── model/							# Data models used in API requests
│   ├── services/
│   │   └── favorites.dart          	# Favorites persistence implemented with shared_preferences library
│   └── ui/
│       ├── cocktail_item.dart      	# Widget of cocktail's tile
│       ├── cocktail_item_tablet.dart 	# Widget of cocktail's tile in tablet layout
│       ├── details.dart            	# Cocktail detail screen
│       ├── drawer.dart             	# Side navigation drawer
│       ├── favorites.dart          	# Favorites screen
│       ├── filter.dart             	# Filter and sort widget
│       └── home.dart              	 	# Main list of cocktails
└── main.dart                       	# App entry point, theme and locale setup
l10n.yaml                           	# Configuration for flutter gen-l10n
pubspec.yaml                        	# Project dependencies and metadata
```

---

## Functions

MVP:
- [X] Show list of cocktails (picture, title).
- [X] Show details of selected drink (ingredients and other information).
- [X] Searching in the list (by name).

Optional functions:
- [X] Light and dark theme.
- [x] Animations.
- [x] Cocktails filter.
- [X] Results sorting.
- [X] Infinite Scroll pagination
- [X] Search debouncing
- [X] Multi-language support (english and polish)
- [X] Search debouncing
- [X] Caching (TTL with clearing old entries after 100 records)
- [X] Favorites mechanism
