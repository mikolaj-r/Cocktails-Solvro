import 'package:cocktails/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../../main.dart';

class SideDrawer extends StatelessWidget {
  // Called when user taps Favorites
  // Allows another widget to use callback
  // Used in home screen, when returning from favorites screen
  final VoidCallback? onFavoritesTap;

  const SideDrawer({super.key, this.onFavoritesTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      child: Column(
        children: [
          Container(
            // Let Drawer take all available space
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.appBarTheme.backgroundColor,
            ),
            child: Column(
              children: [
                // App name
                Text(
                  "Cocktails",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Favorites option
          ListTile(
            leading: const Icon(Icons.favorite),
            title: Text(l10n.favorites),
            onTap: () {
              Navigator.pop(context);
              if (onFavoritesTap != null) {
                onFavoritesTap!();
              } else {
                Navigator.pushNamed(context, '/favorites');
              }
            },
          ),
          // Choose Language option
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.chooseLanguage),
            onTap: () {
              Navigator.pop(context);
              _showLanguageDialog(context);
            },
          ),
          // Change Theme option
          ListTile(
            leading: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            title: Text(isDark ? l10n.lightTheme : l10n.darkTheme),
            onTap: () {
              Navigator.pop(context);
              MyApp.of(context)
                  .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
          ),
          // About option
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.about),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context, l10n);
            },
          ),
        ],
      ),
    );
  }

  // Popup dialog with available languages
  void _showLanguageDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = MyApp.of(context);

    showDialog(
      context: context,
      builder: (builderContext) => AlertDialog(
        title: Text(l10n.chooseLanguage),
        content: Column(
          // Dialog window will take minimum available space
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('English'),
              onTap: () {
                app.setLocale(const Locale('en'));
                Navigator.pop(builderContext);
              },
            ),
            ListTile(
              title: Text('Polski'),
              onTap: () {
                app.setLocale(Locale('pl'));
                Navigator.pop(builderContext);
              },
            )
          ],
        ),
        // Close window action on the bottom of dialog
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(builderContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  // Popup dialog with informations about app
  void _showAboutDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (builderContext) => AlertDialog(
        title: Row(
          children: [
            Text(l10n.about),
          ],
        ),
        content: Text(l10n.aboutText),
        // Close window action on the bottom of dialog
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(builderContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}