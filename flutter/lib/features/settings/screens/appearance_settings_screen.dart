import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../main.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'App theme',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          for (final entry in [
            (ThemeMode.dark, 'Dark', Icons.dark_mode, theme.setDark),
            (ThemeMode.light, 'Light', Icons.light_mode, theme.setLight),
            (
              ThemeMode.system,
              'Use device theme',
              Icons.settings_suggest,
              theme.setSystem,
            ),
          ])
            ListTile(
              leading: Icon(entry.$3),
              title: Text(entry.$2),
              selected: theme.mode == entry.$1,
              trailing: theme.mode == entry.$1 ? const Icon(Icons.check) : null,
              onTap: entry.$4,
            ),
        ],
      ),
    );
  }
}
