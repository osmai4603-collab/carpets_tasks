final class MosquesTable {
  static const MosquesTable _instance = MosquesTable._internal();
  factory MosquesTable() => _instance;
  const MosquesTable._internal();

  final String tableName = 'mosques';

  final String id = 'id';
  final String name = 'name';
  final String city = 'city';
  final String district = 'district';
  final String village = 'village';
  final String latitude = 'latitude';
  final String longitude = 'longitude';
  final String imamName = 'imam_name';
  final String imamPhone = 'imam_phone';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    name,
    city,
    district,
    village,
    latitude,
    longitude,
    imamName,
    imamPhone,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
