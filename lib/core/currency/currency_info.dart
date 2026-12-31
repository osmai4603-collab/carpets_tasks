import 'package:intl/intl.dart';

class CurrencyInfo {
  final String code;
  final String nameEn;
  final String nameAr;
  final String symbol;
  final int decimalDigits;

  const CurrencyInfo({
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.symbol,
    required this.decimalDigits,
  });

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  String format(num value, String languageCode) {
    return '${formatAmount(value, languageCode)} $code';
  }

  String formatAmount(num value, String languageCode) {
    return NumberFormat.decimalPatternDigits(
      locale: languageCode,
      decimalDigits: decimalDigits,
    ).format(value.toDouble());
  }
}

const supportedCurrencies = <CurrencyInfo>[
  CurrencyInfo(
    code: 'YER',
    nameEn: 'Yemeni Rial',
    nameAr: 'ريال يمني',
    symbol: 'ر.ي',
    decimalDigits: 0,
  ),
  CurrencyInfo(
    code: 'USD',
    nameEn: 'US Dollar',
    nameAr: 'دولار أمريكي',
    symbol: r'$',
    decimalDigits: 2,
  ),
  CurrencyInfo(
    code: 'SAR',
    nameEn: 'Saudi Riyal',
    nameAr: 'ريال سعودي',
    symbol: 'ر.س',
    decimalDigits: 2,
  ),
  CurrencyInfo(
    code: 'EUR',
    nameEn: 'Euro',
    nameAr: 'يورو',
    symbol: '€',
    decimalDigits: 2,
  ),
];

CurrencyInfo currencyInfoFor(String code) => supportedCurrencies.firstWhere(
  (currency) => currency.code == code,
  orElse: () => throw ArgumentError.value(code, 'code', 'Unsupported currency'),
);
