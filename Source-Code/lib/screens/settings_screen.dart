import 'package:material_ui/material_ui.dart';

import '../services/rephrase_service.dart';
import '../widgets/responsive_center.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.autoSaveHistory,
    required this.onAutoSaveHistoryChanged,
    required this.historyCount,
    required this.onClearHistory,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final AppLanguage selectedLanguage;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final bool autoSaveHistory;
  final ValueChanged<bool> onAutoSaveHistoryChanged;
  final int historyCount;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          _SettingsGroupTitle(title: 'Appearance', textTheme: textTheme, colors: colors),
          const SizedBox(height: 8),
          Card(
            color: colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose how Smartly looks on your device.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 18),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          onThemeModeChanged(selection.first);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsGroupTitle(title: 'Writing & Language', textTheme: textTheme, colors: colors),
          const SizedBox(height: 8),
          Card(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.language_rounded, color: colors.primary),
                  title: const Text('Default Language'),
                  subtitle: Text(selectedLanguage.label),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<AppLanguage>(
                      value: selectedLanguage,
                      onChanged: (value) {
                        if (value != null) onLanguageChanged(value);
                      },
                      items: [
                        for (final lang in AppLanguage.values)
                          DropdownMenuItem(
                            value: lang,
                            child: Text(lang.label),
                          ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(Icons.history_rounded, color: colors.primary),
                  title: const Text('Save rewrite history'),
                  subtitle: const Text('Automatically store rewrites for quick reuse'),
                  value: autoSaveHistory,
                  onChanged: onAutoSaveHistoryChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsGroupTitle(title: 'Data & Storage', textTheme: textTheme, colors: colors),
          const SizedBox(height: 8),
          Card(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: colors.error),
              title: const Text('Clear rewrite history'),
              subtitle: Text(
                historyCount == 0
                    ? 'No saved rewrites'
                    : '$historyCount saved ${historyCount == 1 ? 'rewrite' : 'rewrites'}',
              ),
              trailing: TextButton(
                onPressed: historyCount == 0
                    ? null
                    : () {
                        onClearHistory();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Rewrite history cleared'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                child: const Text('Clear'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsGroupTitle(title: 'About', textTheme: textTheme, colors: colors),
          const SizedBox(height: 8),
          Card(
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.bolt_rounded, color: colors.primary),
                  title: const Text('Smartly'),
                  subtitle: const Text('Version 1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.lock_outline_rounded, color: colors.primary),
                  title: const Text('Offline & Private'),
                  subtitle: const Text('All notes, calculations, and rewrites stay on your device.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsGroupTitle extends StatelessWidget {
  const _SettingsGroupTitle({
    required this.title,
    required this.textTheme,
    required this.colors,
  });

  final String title;
  final TextTheme textTheme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: textTheme.titleSmall?.copyWith(
        color: colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
