import 'package:flutter/material.dart';

import '../currency/currency_info.dart';
import '../../l10n/app_localizations.dart';

class CurrencySelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const CurrencySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: localization.currencyCodeLabel),
      items: supportedCurrencies
          .map(
            (currency) => DropdownMenuItem(
              value: currency.code,
              child: Text(
                '${currency.code} - ${currency.nameFor(locale.languageCode)}',
              ),
            ),
          )
          .toList(),
      onChanged: (code) {
        if (code != null) onChanged(code);
      },
    );
  }
}
