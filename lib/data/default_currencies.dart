import '../models/currency.dart';

final List<Currency> defaultCurrencies = [
  Currency(code: 'KRW', name: '대한민국 원', flagEmoji: '🇰🇷', order: 0),
  Currency(code: 'USD', name: '미국 달러', flagEmoji: '🇺🇸', order: 1),
  Currency(code: 'JPY', name: '일본 엔', flagEmoji: '🇯🇵', order: 2),
  Currency(code: 'EUR', name: '유로', flagEmoji: '🇪🇺', order: 3),
  Currency(code: 'CNY', name: '중국 위안', flagEmoji: '🇨🇳', order: 4),
  Currency(code: 'GBP', name: '영국 파운드', flagEmoji: '🇬🇧', order: 5),
];
