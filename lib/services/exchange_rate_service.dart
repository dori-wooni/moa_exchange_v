import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/exchange_rate.dart';
import '../utils/input_validator.dart';

class ExchangeRateService {
  static const _timeout = Duration(seconds: 10);

  /// Fetches latest USD-based rates from ExchangeRate-API.
  /// Throws [ExchangeRateException] on any failure.
  Future<ExchangeRate> fetchLatestRates() async {
    if (!AppConfig.hasApiKey) {
      throw ExchangeRateException('API key not configured');
    }

    final uri = Uri.https(
      'v6.exchangerate-api.com',
      '/v6/${AppConfig.apiKey}/latest/USD',
    );

    try {
      final response =
          await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ExchangeRateException(
            'HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['result'] != 'success') {
        throw ExchangeRateException(
            'API error: ${data['error-type'] ?? 'unknown'}');
      }

      final rawRates = data['conversion_rates'] as Map<String, dynamic>? ?? {};
      final validRates = <String, double>{};
      for (final entry in rawRates.entries) {
        final rate = (entry.value as num?)?.toDouble() ?? 0;
        if (InputValidator.isValidRate(rate)) {
          validRates[entry.key] = rate;
        }
      }

      return ExchangeRate(
        baseCurrency: 'USD',
        rates: validRates,
        lastUpdated: DateTime.now().toUtc(),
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
