final class CurrenciesTable {
  static const CurrenciesTable _instance = CurrenciesTable._internal();
  factory CurrenciesTable() => _instance;
  const CurrenciesTable._internal();

  final String tableName = 'currencies';
  final String code = 'code';
  final String nameEn = 'name_en';
  final String nameAr = 'name_ar';
  final String symbol = 'symbol';
  final String decimalDigits = 'decimal_digits';
  final String isActive = 'is_active';
}
