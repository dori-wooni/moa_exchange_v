class ExchangeRate {
  final String baseCurrency;
  final Map<String, double> rates;
  final DateTime lastUpdated;

  const ExchangeRate({
    required this.baseCurrency,
    required this.rates,
    required this.lastUpdated,
  });

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
    final rates = rawRates.map(
      (k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0.0),
    );
    return ExchangeRate(
      baseCurrency: json['baseCurrency'] as String? ?? 'USD',
      rates: rates,
      lastUpdated: DateTime.tryParse(json['lastUpdated'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'baseCurrency': baseCurrency,
        'rates': rates,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  /// Convert [amount] from [fromCode] to [toCode].
  /// Returns null if rates are missing or invalid.
  double? convert(double amount, String fromCode, String toCode) {
    if (fromCode == toCode) return amount;
    final fromRate = rates[fromCode];
    final toRate = rates[toCode];
    if (fromRate == null || toRate == null) return null;
    if (fromRate == 0) return null;
    final result = amount * (toRate / fromRate);
    if (result.isNaN || result.isInfinite || result < 0) return null;
    return result;
  }
}
