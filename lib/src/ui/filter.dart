import 'package:cocktails/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

enum SortOptions { nameAZ, nameZA }

// Stateful Widget handling sorting and filtering cocktails
// It has state because UI is updating when user makes choice

class FilterSort extends StatefulWidget {
  // null -> show all
  // true -> alcoholic only
  // false -> non-alcoholic only
  final bool? alcoholFilter;

  final String? selectedCategory;
  final String? selectedGlass;
  final SortOptions sortOption;

  // Function called when filters are applied
  final Function({
    required bool? alcoholFilter,
    required String? selectedCategory,
    required String? selectedGlass,
    required SortOptions sortOption,
  }) onApply;

  const FilterSort({
    super.key,
    required this.alcoholFilter,
    required this.selectedCategory,
    required this.selectedGlass,
    required this.sortOption,
    required this.onApply,
  });

  @override
  State<FilterSort> createState() => _FilterSortState();
}

class _FilterSortState extends State<FilterSort> {
  late bool? _alcoholFilter;
  late String? _selectedCategory;
  late String? _selectedGlass;
  late SortOptions _sortOption;

  static const List<String> _categories = [
    'Cocktail', 'Ordinary Drink', 'Punch / Party Drink', 'Shake',
    'Other / Unknown', 'Cocoa', 'Shot', 'Coffee / Tea',
    'Homemade Liqueur', 'Soft Drink',
  ];

  static const List<String> _glasses = [
    'Highball glass', 'Old-fashioned glass', 'Cocktail glass', 'Copper Mug',
    'Whiskey Glass', 'Collins glass', 'Pousse cafe glass', 'Champagne flute',
    'Whiskey sour glass', 'Brandy snifter', 'White wine glass',
    'Nick and Nora Glass', 'Hurricane glass', 'Coffee mug', 'Shot glass',
    'Jar', 'Irish coffee cup', 'Punch bowl', 'Pitcher', 'Pint glass',
    'Cordial glass', 'Beer mug', 'Margarita/Coupette glass', 'Beer pilsner',
    'Beer Glass', 'Parfait glass', 'Wine Glass', 'Mason jar',
    'Margarita glass', 'Martini Glass', 'Balloon Glass', 'Coupe Glass',
  ];

  @override
  void initState() {
    super.initState();
    _alcoholFilter = widget.alcoholFilter;
    _selectedCategory = widget.selectedCategory;
    _selectedGlass = widget.selectedGlass;
    _sortOption = widget.sortOption;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      expand: false,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.filter, style: TextStyle(fontSize: 24)),
                  TextButton(
                    onPressed: () => setState(() {
                      _alcoholFilter = null;
                      _selectedCategory = null;
                      _selectedGlass = null;
                      _sortOption = SortOptions.nameAZ;
                    }),
                    child: Text(l10n.clearFilters),
                  ),
                ],
              ),
            ),
            // Scrollable area with filtering and sorting options
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(5),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(l10n.sortBy, style: TextStyle(fontSize: 20)),
                  ),
                  Wrap(
                    spacing: 8,
                    children: SortOptions.values.map((opt) {
                      final labels = {
                        SortOptions.nameAZ: l10n.sortNameAZ,
                        SortOptions.nameZA: l10n.sortNameZA,
                      };
                      return ChoiceChip(
                        label: Text(labels[opt]!),
                        selected: _sortOption == opt,
                        onSelected: (_) => setState(() => _sortOption = opt),
                      );
                    }).toList(),
                  ),
                  // Alcohol
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(l10n.alcoholic, style: TextStyle(fontSize: 20)),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.all),
                        selected: _alcoholFilter == null,
                        onSelected: (_) =>
                            setState(() => _alcoholFilter = null),
                      ),
                      ChoiceChip(
                        label: Text(l10n.alcoholic),
                        selected: _alcoholFilter == true,
                        onSelected: (_) =>
                            setState(() => _alcoholFilter = true),
                      ),
                      ChoiceChip(
                        label: Text(l10n.nonAlcoholic),
                        selected: _alcoholFilter == false,
                        onSelected: (_) =>
                            setState(() => _alcoholFilter = false),
                      ),
                    ],
                  ),
                  // Category
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(l10n.category, style: TextStyle(fontSize: 20)),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.all),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      ..._categories.map((cat) => ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          )),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(l10n.glassType, style: TextStyle(fontSize: 20)),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.all),
                        selected: _selectedGlass == null,
                        onSelected: (_) =>
                            setState(() => _selectedGlass = null),
                      ),
                      ..._glasses.map((glass) => ChoiceChip(
                            label: Text(glass),
                            selected: _selectedGlass == glass,
                            onSelected: (_) =>
                                setState(() => _selectedGlass = glass),
                          )),
                    ],
                  ),
                ],
              ),
            ),

            // Apply button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  widget.onApply(
                    alcoholFilter: _alcoholFilter,
                    selectedCategory: _selectedCategory,
                    selectedGlass: _selectedGlass,
                    sortOption: _sortOption,
                  );
                  Navigator.pop(context);
                },
                child: Text(l10n.filter,
                    style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}