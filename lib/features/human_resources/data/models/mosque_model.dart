import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';

class MosqueModel extends MosqueEntity {
  const MosqueModel({
    super.id,
    required super.name,
    required super.city,
    required super.district,
    super.village,
    super.latitude,
    super.longitude,
    required super.imamName,
    required super.imamPhone,
    required super.createdAt,
    required super.updatedAt,
    super.isDeleted,
  });

  factory MosqueModel.fromMap(Map<String, dynamic> map) {
    return MosqueModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      city: map['city'] as String,
      district: map['district'] as String,
      village: map['village'] as String?,
      latitude: map['latitude'] != null
          ? (map['latitude'] as num).toDouble()
          : null,
      longitude: map['longitude'] != null
          ? (map['longitude'] as num).toDouble()
          : null,
      imamName: map['imam_name'] as String,
      imamPhone: map['imam_phone'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  factory MosqueModel.fromEntity(MosqueEntity entity) {
    return MosqueModel(
      id: entity.id,
      name: entity.name,
      city: entity.city,
      district: entity.district,
      village: entity.village,
      latitude: entity.latitude,
      longitude: entity.longitude,
      imamName: entity.imamName,
      imamPhone: entity.imamPhone,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  @override
  MosqueModel copyWith({
    int? id,
    String? name,
    String? city,
    String? district,
    String? village,
    double? latitude,
    double? longitude,
    String? imamName,
    String? imamPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MosqueModel(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      district: district ?? this.district,
      village: village ?? this.village,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imamName: imamName ?? this.imamName,
      imamPhone: imamPhone ?? this.imamPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'city': city,
      'district': district,
      'village': village,
      'latitude': latitude,
      'longitude': longitude,
      'imam_name': imamName,
      'imam_phone': imamPhone,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }
}
