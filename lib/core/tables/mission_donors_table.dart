final class MissionDonorsTable {
  static const MissionDonorsTable _instance = MissionDonorsTable._internal();
  factory MissionDonorsTable() => _instance;
  const MissionDonorsTable._internal();

  final String tableName = 'mission_donors';

  final String id = 'id';
  final String missionId = 'mission_id';
  final String donorId = 'donor_id';
  final String contributionAmount = 'contribution_amount';
  final String currencyCode = 'currency_code';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    missionId,
    donorId,
    contributionAmount,
    currencyCode,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
