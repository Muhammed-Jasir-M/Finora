class CurrencyInfo {
  const CurrencyInfo({
    required this.symbol,
    required this.code,
    required this.name,
  });

  final String symbol;
  final String code;
  final String name;
}

class CurrencyOptions {
  CurrencyOptions._();

  static const defaultSymbol = '₹';

  static const List<CurrencyInfo> all = [
    CurrencyInfo(symbol: '₹', code: 'INR', name: 'Indian Rupee'),
    CurrencyInfo(symbol: '\$', code: 'USD', name: 'US Dollar'),
    CurrencyInfo(symbol: '€', code: 'EUR', name: 'Euro'),
    CurrencyInfo(symbol: '£', code: 'GBP', name: 'British Pound'),
    CurrencyInfo(symbol: '¥', code: 'JPY', name: 'Japanese Yen'),
    CurrencyInfo(symbol: '₩', code: 'KRW', name: 'South Korean Won'),
    CurrencyInfo(symbol: '₽', code: 'RUB', name: 'Russian Ruble'),
    CurrencyInfo(symbol: '₱', code: 'PHP', name: 'Philippine Peso'),
    CurrencyInfo(symbol: '฿', code: 'THB', name: 'Thai Baht'),
    CurrencyInfo(symbol: '₫', code: 'VND', name: 'Vietnamese Dong'),
    CurrencyInfo(symbol: '₪', code: 'ILS', name: 'Israeli New Shekel'),
    CurrencyInfo(symbol: '₦', code: 'NGN', name: 'Nigerian Naira'),
  ];

  static List<String> get symbols => all.map((c) => c.symbol).toList();

  static CurrencyInfo find(String symbol) {
    return all.firstWhere(
      (c) => c.symbol == symbol,
      orElse: () => CurrencyInfo(symbol: symbol, code: '', name: 'Currency'),
    );
  }
}
