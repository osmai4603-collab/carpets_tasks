import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';

class TransporterModel extends TransporterEntity {
  const TransporterModel({
    super.id,
    required super.name,
    required super.phone,
    required super.type,
    super.routes,
    super.address,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    super.isDeleted,
  });

  factory TransporterModel.fromMap(Map<String, dynamic> map) {
    return TransporterModel(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      type: TransporterTypeEnum.of(map['type'] as String),
      routes: map['routes'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  factory TransporterModel.fromEntity(TransporterEntity entity) {
    return entity is TransporterModel
        ? entity
        : TransporterModel(
            id: entity.id,
            name: entity.name,
            phone: entity.phone,
            type: entity.type,
            routes: entity.routes,
            address: entity.address,
            notes: entity.notes,
            createdAt: entity.createdAt,
            updatedAt: entity.updatedAt,
            isDeleted: entity.isDeleted,
          );
  }

  TransporterModel copyWith({
    int? id,
    String? name,
    String? phone,
    TransporterTypeEnum? type,
    String? routes,
    String? address,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return TransporterModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      routes: routes ?? this.routes,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'type': type.name,
      'routes': routes,
      'address': address,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }
}
