enum ReportType {
  campaign,
  costs,
  workerStatement,
  transporterStatement,
  mosqueStatus,
}

class ReportOption {
  final int id;
  final String name;
  final String currencyCode;

  const ReportOption({
    required this.id,
    required this.name,
    this.currencyCode = 'YER',
  });
}

class ReportSnapshot {
  final ReportType type;
  final String campaignName;
  final DateTime generatedAt;
  final Map<String, List<Map<String, Object?>>> sections;

  const ReportSnapshot({
    required this.type,
    required this.campaignName,
    required this.generatedAt,
    required this.sections,
  });
}
