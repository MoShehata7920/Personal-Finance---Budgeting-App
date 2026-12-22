import 'package:intl/intl.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });
}

class CurrencyHelper {
  static const List<CurrencyOption> supportedCurrencies = [
    CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyOption(code: 'EGP', symbol: 'E£', name: 'Egyptian Pound'),
    CurrencyOption(code: 'SAR', symbol: 'SAR ', name: 'Saudi Riyal'),
    CurrencyOption(code: 'AED', symbol: 'AED ', name: 'UAE Dirham'),
    CurrencyOption(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar'),
    CurrencyOption(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar'),
    CurrencyOption(code: 'JPY', symbol: '¥', name: 'Japanese Yen'),
    CurrencyOption(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
    CurrencyOption(code: 'TRY', symbol: '₺', name: 'Turkish Lira'),
  ];

  static CurrencyOption byCode(String code) {
    return supportedCurrencies.firstWhere(
      (c) => c.code == code,
      orElse: () => supportedCurrencies.first,
    );
  }

  static String format(
    double amount, {
    String currencyCode = 'USD',
    int decimals = 2,
    bool showSign = false,
  }) {
    final option = byCode(currencyCode);
    final absVal = amount.abs();
    final formatter = NumberFormat.currency(
      symbol: option.symbol,
      decimalDigits: decimals,
    );
    final formatted = formatter.format(absVal);
    if (amount < 0) {
      return '-$formatted';
    }
    if (showSign && amount > 0) {
      return '+$formatted';
    }
    return formatted;
  }

  static String formatCompact(
    double amount, {
    String currencyCode = 'USD',
  }) {
    final option = byCode(currencyCode);
    final formatter = NumberFormat.compactCurrency(
      symbol: option.symbol,
      decimalDigits: 1,
    );
    return formatter.format(amount);
  }
}
