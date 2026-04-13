import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/exchange_rate.dart';
import '../utils/input_validator.dart';

class ExchangeRateService {
  static const _timeout = Duration(seconds: 10);
  static const _ratesUrl = 'moa-exchange-api.vercel.app';

  /// Fetches latest USD-based rates from the proxy server.
  /// Throws [ExchangeRateException] on any failure.
  Future<ExchangeRate> fetchLatestRates() async {
    final uri = Uri.https(_ratesUrl, '/api/rates');

    try {
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ExchangeRateException('HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ExchangeRateException(
            'API error: ${data['error'] ?? 'unknown'}');
      }

      final rawRates = data['rates'] as Map<String, dynamic>? ?? {};
      final validRates = <String, double>{};
      for (final entry in rawRates.entries) {
        final rate = (entry.value as num?)?.toDouble() ?? 0;
        if (InputValidator.isValidRate(rate)) {
          validRates[entry.key] = rate;
        }
      }

      final cachedAt =
          DateTime.tryParse(data['cachedAt'] as String? ?? '')?.toUtc() ??
              DateTime.now().toUtc();

      return ExchangeRate(
        baseCurrency: 'USD',
        rates: validRates,
        lastUpdated: cachedAt,
      );
    } on SocketException {
      throw ExchangeRateException('No internet connection');
    } on TimeoutException {
      throw ExchangeRateException('Request timed out');
    } on FormatException {
      throw ExchangeRateException('Invalid response format');
    }
  }
}

class ExchangeRateException implements Exception {
  final String message;
  ExchangeRateException(this.message);

  @override
  String toString() => 'ExchangeRateException: $message';
}
