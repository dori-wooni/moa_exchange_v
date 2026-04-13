class Currency {
  final String code;
  final String name;
  final String flagEmoji;
  bool isFavorite;
  int order;

  Currency({
    required this.code,
    required this.name,
    required this.flagEmoji,
    this.isFavorite = false,
    this.order = 0,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      flagEmoji: json['flagEmoji'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
      order: json['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'flagEmoji': flagEmoji,
        'isFavorite': isFavorite,
        'order': order,
      };

  Currency copyWith({
    String? code,
    String? name,
    String? flagEmoji,
    bool? isFavorite,
    int? order,
  }) {
    return Currency(
      code: code ?? this.code,
      name: name ?? this.name,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      isFavorite: isFavorite ?? this.isFavorite,
      order: order ?? this.order,
    );
  }

  static int comparator(Currency a, Currency b) {
    if (a.isFavorite != b.isFavorite) {
      return a.isFavorite ? -1 : 1;
    }
    return a.order.compareTo(b.order);
  }
}
