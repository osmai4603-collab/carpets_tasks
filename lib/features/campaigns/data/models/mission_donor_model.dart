import '../../../../core/tables/mission_donors_table.dart';
import '../../domain/entities/mission_donor_entity.dart';

class MissionDonorModel extends MissionDonorEntity {
  const MissionDonorModel({
    required super.id,
    required super.missionId,
    required super.donorId,
    super.contributionAmount,
    super.currencyCode,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory MissionDonorModel.fromJson(Map<String, dynamic> json) {
    final table = MissionDonorsTable();
    return MissionDonorModel(
      id: json[table.id] as int,
      missionId: json[table.missionId] as int,
      donorId: json[table.donorId] as int,
      contributionAmount: (json[table.contributionAmount] as num?)?.toDouble(),
      currencyCode: json[table.currencyCode] as String? ?? 'YER',
      createdAt: json[table.createdAt] as String,
      updatedAt: json[table.updatedAt] as String,
      isDeleted: (json[table.isDeleted] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final table = MissionDonorsTable();
    return {
      if (id != 0) table.id: id,
      table.missionId: missionId,
      table.donorId: donorId,
      table.contributionAmount: contributionAmount,
      table.currencyCode: currencyCode,
      table.createdAt: createdAt,
      table.updatedAt: updatedAt,
      table.isDeleted: isDeleted ? 1 : 0,
    };
  }

  factory MissionDonorModel.fromEntity(MissionDonorEntity entity) {
    return MissionDonorModel(
      id: entity.id,
      missionId: entity.missionId,
      donorId: entity.donorId,
      contributionAmount: entity.contributionAmount,
      currencyCode: entity.currencyCode,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  MissionDonorModel copyWith({
    int? id,
    int? missionId,
    int? donorId,
    double? contributionAmount,
    String? currencyCode,
    String? createdAt,
    String? updatedAt,
    bool? isDeleted,
  }) {
    return MissionDonorModel(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      donorId: donorId ?? this.donorId,
      contributionAmount: contributionAmount ?? this.contributionAmount,
      currencyCode: currencyCode ?? this.currencyCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
