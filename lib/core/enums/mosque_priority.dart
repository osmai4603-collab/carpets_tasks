import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class MosquePriority extends AppEnum {
  const MosquePriority();

  static const normal = NormalPriority._();
  static const important = ImportantPriority._();

  static const values = [important, normal];

  static MosquePriority fromName(String name) {
    return values.firstWhere((e) => e.name == name, orElse: () => normal);
  }
}

class ImportantPriority extends MosquePriority {
  const ImportantPriority._();
  @override
  String get name => 'important';
  @override
  int get index => 0;
  @override
  String displayName(AppLocalizations localization) =>
      localization.priorityImportant;
}

class NormalPriority extends MosquePriority {
  const NormalPriority._();
  @override
  String get name => 'normal';
  @override
  int get index => 1;
  @override
  String displayName(AppLocalizations localization) =>
      localization.priorityNormal;
}
