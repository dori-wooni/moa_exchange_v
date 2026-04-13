import 'package:flutter/foundation.dart';
import '../data/default_exchange_rates.dart';
import '../models/exchange_rate.dart';
import '../services/exchange_rate_service.dart';
import '../services/storage_service.dart';

class ExchangeRateProvider extends ChangeNotifier {
  final ExchangeRateService _service;
  final StorageService _storage;

  ExchangeRate _rates = fallbackExchangeRate;
  bool _isLoading = false;
  bool _isOffline = false;
  bool _usingFallback = false;

  ExchangeRateProvider(this._service, this._storage);

  ExchangeRate get rates => _rates;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  bool get usingFallback => _usingFallback;

  Duration get cacheAge =>
      DateTime.now().toUtc().difference(_rates.lastUpdated);

  Future<void> initialize() async {
    final cached = _storage.loadExchangeRates();
    if (cached != null) {
      _rates = cached;
      _isOffline = false;
      _usingFallback = false;
      notifyListeners();
    }
    // Always try to refresh from API on startup
    await _fetch(silent: cached != null);
  }

  Future<void> refresh() async {
    await _fetch(silent: false);
  }

  Future<void> _fetch({required bool silent}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final fresh = await _service.fetchLatestRates();
      _rates = fresh;
      _isOffline = false;
      _usingFallback = false;
      await _storage.saveExchangeRates(fresh);
    } catch (_) {
      final cached = _storage.loadExchangeRates();
      if (cached != null) {
        _rates = cached;
        _isOffline = true;
        _usingFallback = false;
      } else {
        _rates = fallbackExchangeRate;
        _isOffline = true;
        _usingFallback = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
