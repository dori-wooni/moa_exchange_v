import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../services/storage_service.dart';

class AppSettingsProvider extends ChangeNotifier {
  final StorageService _storage;
  late AppSettings _settings;

  AppSettingsProvider(this._storage);

  AppSettings get settings => _settings;
  String get baseCurrencyCode => _settings.baseCurrencyCode;
  String get lastInputValue => _settings.lastInputValue;
  int get decimalPlaces => _settings.decimalPlaces;
  String get themeMode => _settings.themeMode;

  Future<void> initialize() async {
    _settings = _storage.loadSettings() ?? AppSettings();
    notifyListeners();
  }

  Future<void> setBaseCurrency(String code) async {
    _settings.baseCurrencyCode = code;
    await _save();
    notifyListeners();
  }

  Future<void> setInput(String value) async {
    _settings.lastInputValue = value;
    await _save();
    notifyListeners();
  }

  Future<void> setDecimalPlaces(int places) async {
    _settings.decimalPlaces = places;
    await _save();
    notifyListeners();
  }

  Future<void> setThemeMode(String mode) async {
    _settings.themeMode = mode;
    await _save();
    notifyListeners();
  }

  Future<void> _save() => _storage.saveSettings(_settings);
}
