import 'package:flutter/foundation.dart';
import '../data/default_currencies.dart';
import '../models/currency.dart';
import '../services/storage_service.dart';

class CurrencyProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Currency> _currencies = [];

  CurrencyProvider(this._storage);

  List<Currency> get currencies => List.unmodifiable(_currencies);

  bool containsCode(String code) =>
      _currencies.any((c) => c.code == code);

  Future<void> initialize() async {
    final saved = _storage.loadCurrencies();
    if (saved != null && saved.length >= 2) {
      _currencies = saved;
    } else {
      _currencies = List.from(defaultCurrencies);
      await _save();
    }
    _sort();
    notifyListeners();
  }

  Future<void> addCurrency(Currency currency) async {
    if (containsCode(currency.code)) return;
    final maxOrder =
        _currencies.isEmpty ? 0 : _currencies.map((c) => c.order).reduce((a, b) => a > b ? a : b);
    _currencies.add(currency.copyWith(order: maxOrder + 1));
    _sort();
    await _save();
    notifyListeners();
  }

  Future<void> removeCurrency(String code, String baseCurrencyCode) async {
    if (code == baseCurrencyCode) return; // can't delete base
    if (_currencies.length <= 2) return;  // min 2 currencies
    _currencies.removeWhere((c) => c.code == code);
    _reindex();
    _sort();
    await _save();
    notifyListeners();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final item = _currencies.removeAt(oldIndex);
    _currencies.insert(newIndex, item);
    _reindex();
    await _save();
    notifyListeners();
  }

  Future<void> toggleFavorite(String code) async {
    final idx = _currencies.indexWhere((c) => c.code == code);
    if (idx == -1) return;
    _currencies[idx].isFavorite = !_currencies[idx].isFavorite;
    _sort();
    await _save();
    notifyListeners();
  }

  Future<void> resetToDefaults() async {
    _currencies = List.from(defaultCurrencies);
    _sort();
    await _save();
    notifyListeners();
  }

  void _sort() => _currencies.sort(Currency.comparator);

  void _reindex() {
    for (var i = 0; i < _currencies.length; i++) {
      _currencies[i].order = i;
    }
  }

  Future<void> _save() => _storage.saveCurrencies(_currencies);
}
