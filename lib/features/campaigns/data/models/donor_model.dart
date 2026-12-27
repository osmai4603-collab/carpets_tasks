import '../../../../core/tables/donors_table.dart';
import '../../domain/entities/donor_entity.dart';

class DonorModel extends DonorEntity {
  const DonorModel({
    required super.id,
    required super.name,
    required super.phone,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory DonorModel.fromJson(Map<String, dynamic> json) {
    final table = DonorsTable();
    return DonorModel(
      id: json[table.id] as int,
      name: json[table.name] as String,
      phone: json[table.phone] as String,
      notes: json[table.notes] as String?,
      createdAt: json[table.createdAt] as String,
      updatedAt: json[table.updatedAt] as String,
      isDeleted: (json[table.isDeleted] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final table = DonorsTable();
    return {
      if (id != 0) table.id: id,
      table.name: name,
      table.phone: phone,
      table.notes: notes,
      table.createdAt: createdAt,
      table.updatedAt: updatedAt,
      table.isDeleted: isDeleted ? 1 : 0,
    };
  }

  factory DonorModel.fromEntity(DonorEntity entity) {
    return DonorModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  DonorModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? notes,
    String? createdAt,
    String? updatedAt,
    bool? isDeleted,
  }) {
    return DonorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
