import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

sealed class AppLocale {
  const AppLocale._();

  static const Locale ar = Locale('ar');
  static const Locale en = Locale(
    'en',
  ); // نتركه كخيار مستقبلي برغم أن الخطة الحالية تدعم العربية فقط

  static const List<Locale> supportedLocales = [ar];

  static const List<LocalizationsDelegate> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static Locale get defaultLocale => ar;
}
