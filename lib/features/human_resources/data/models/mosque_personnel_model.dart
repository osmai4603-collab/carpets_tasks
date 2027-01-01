import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/core/tables/mosque_personnel_table.dart';

class MosquePersonnelModel extends MosquePersonnelEntity {
  const MosquePersonnelModel({
    super.id,
    required super.mosqueId,
    required super.role,
    required super.name,
    super.phone,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    super.isDeleted,
  });

  factory MosquePersonnelModel.fromMap(Map<String, dynamic> map) {
    final table = MosquePersonnelTable();
    final role = switch (map['role']) {
      'imam' => MosquePersonnelRole.imam,
      'agent' => MosquePersonnelRole.agent,
      final value => throw FormatException(
        'Unsupported mosque personnel role: $value',
      ),
    };
    return MosquePersonnelModel(
      id: map[table.id] as int?,
      mosqueId: map[table.mosqueId] as int,
      role: role,
      name: map[table.name] as String,
      phone: map[table.phone] as String?,
      notes: map[table.notes] as String?,
      createdAt: DateTime.parse(map[table.createdAt] as String),
      updatedAt: DateTime.parse(map[table.updatedAt] as String),
      isDeleted: (map[table.isDeleted] as int? ?? 0) == 1,
    );
  }

  factory MosquePersonnelModel.fromEntity(MosquePersonnelEntity entity) {
    return MosquePersonnelModel(
      id: entity.id,
      mosqueId: entity.mosqueId,
      role: entity.role,
      name: entity.name,
      phone: entity.phone,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    final table = MosquePersonnelTable();
    return {
      if (id != null) table.id: id,
      table.mosqueId: mosqueId,
      table.role: role.name,
      table.name: name,
      table.phone: phone,
      table.notes: notes,
      table.createdAt: createdAt.toIso8601String(),
      table.updatedAt: updatedAt.toIso8601String(),
      table.isDeleted: isDeleted ? 1 : 0,
    };
  }
}
