import 'package:flutter/material.dart';
import 'app_settings_provider.dart';

class ThemeProvider extends ChangeNotifier {
  final AppSettingsProvider _settingsProvider;

  ThemeProvider(this._settingsProvider) {
    _settingsProvider.addListener(_onSettingsChanged);
  }

  void _onSettingsChanged() => notifyListeners();

  ThemeMode get themeMode {
    switch (_settingsProvider.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  void dispose() {
    _settingsProvider.removeListener(_onSettingsChanged);
    super.dispose();
  }
}
