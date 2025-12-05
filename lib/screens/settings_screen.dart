import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('settings')),
      ),
      body: ListView(
        children: [
          _SectionTitle(localizations.translate('dark_mode')),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return SwitchListTile(
                title: const Text('Dark Mode'),
                value: themeProvider.isDarkMode,
                onChanged: (_) => themeProvider.toggleTheme(),
              );
            },
          ),
          const Divider(),
          _SectionTitle(localizations.translate('language')),
          Consumer<LocaleProvider>(
            builder: (context, localeProvider, _) {
              return Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('English'),
                    value: 'en',
                    groupValue: localeProvider.locale,
                    onChanged: (value) => localeProvider.setLocale(value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Français'),
                    value: 'fr',
                    groupValue: localeProvider.locale,
                    onChanged: (value) => localeProvider.setLocale(value!),
                  ),
                  RadioListTile<String>(
                    title: const Text('العربية'),
                    value: 'ar',
                    groupValue: localeProvider.locale,
                    onChanged: (value) => localeProvider.setLocale(value!),
                  ),
                ],
              );
            },
          ),
          const Divider(),
          _SectionTitle('Effects'),
          Consumer<SettingsProvider>(
            builder: (context, settings, _) {
              return Column(
                children: [
                  SwitchListTile(
                    title: Text(localizations.translate('sound')),
                    value: settings.soundEnabled,
                    onChanged: (value) => settings.setSoundEnabled(value),
                  ),
                  SwitchListTile(
                    title: Text(localizations.translate('vibration')),
                    value: settings.vibrationEnabled,
                    onChanged: (value) => settings.setVibrationEnabled(value),
                  ),
                  SwitchListTile(
                    title: Text(localizations.translate('notifications')),
                    value: settings.notificationsEnabled,
                    onChanged: (value) =>
                        settings.setNotificationsEnabled(value),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF6366F1),
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
