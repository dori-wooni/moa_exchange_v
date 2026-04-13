class AppSettings {
  String baseCurrencyCode;
  String lastInputValue;
  int decimalPlaces;
  String themeMode;

  AppSettings({
    this.baseCurrencyCode = 'KRW',
    this.lastInputValue = '0',
    this.decimalPlaces = 2,
    this.themeMode = 'system',
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      baseCurrencyCode: json['baseCurrencyCode'] as String? ?? 'KRW',
      lastInputValue: json['lastInputValue'] as String? ?? '0',
      decimalPlaces: json['decimalPlaces'] as int? ?? 2,
      themeMode: json['themeMode'] as String? ?? 'system',
    );
  }

  Map<String, dynamic> toJson() => {
        'baseCurrencyCode': baseCurrencyCode,
        'lastInputValue': lastInputValue,
        'decimalPlaces': decimalPlaces,
        'themeMode': themeMode,
      };

  AppSettings copyWith({
    String? baseCurrencyCode,
    String? lastInputValue,
    int? decimalPlaces,
    String? themeMode,
  }) {
    return AppSettings(
      baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
      lastInputValue: lastInputValue ?? this.lastInputValue,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
