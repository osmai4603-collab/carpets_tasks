import 'package:carpets_tasks/l10n/app_localizations.dart';

abstract class AppEnum {
  const AppEnum();

  String get name;
  int get index;

  // سنقوم بتمرير AppLocalizations لاحقاً عند تهيئة نظام الترجمة
  String displayName(AppLocalizations localization);

  @override
  String toString() {
    return name;
  }
}
