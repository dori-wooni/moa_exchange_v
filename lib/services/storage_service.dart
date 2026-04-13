import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/currency.dart';
import '../models/exchange_rate.dart';

class StorageService {
  static const _keyCurrencyList = 'currency_list';
  static const _keyExchangeRates = 'exchange_rates';
  static const _keyAppSettings = 'app_settings';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- Currency List ---

  List<Currency>? loadCurrencies() {
    try {
      final raw = _prefs.getString(_keyCurrencyList);
      if (raw == null) return null;
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Currency.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _prefs.remove(_keyCurrencyList);
      return null;
    }
  }

  Future<void> saveCurrencies(List<Currency> currencies) async {
    final json = jsonEncode(currencies.map((c) => c.toJson()).toList());
    await _prefs.setString(_keyCurrencyList, json);
  }

  // --- Exchange Rates ---

  ExchangeRate? loadExchangeRates() {
    try {
      final raw = _prefs.getString(_keyExchangeRates);
      if (raw == null) return null;
      return ExchangeRate.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _prefs.remove(_keyExchangeRates);
      return null;
    }
  }

  Future<void> saveExchangeRates(ExchangeRate rates) async {
    await _prefs.setString(_keyExchangeRates, jsonEncode(rates.toJson()));
  }

  Future<void> clearExchangeRates() async {
    await _prefs.remove(_keyExchangeRates);
  }

  // --- App Settings ---

  AppSettings? loadSettings() {
    try {
      final raw = _prefs.getString(_keyAppSettings);
      if (raw == null) return null;
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _prefs.remove(_keyAppSettings);
      return null;
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_keyAppSettings, jsonEncode(settings.toJson()));
  }
}
