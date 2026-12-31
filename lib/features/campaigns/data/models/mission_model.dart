import '../../../../core/enums/mission_status_enum.dart';
import '../../../../core/tables/missions_table.dart';
import '../../domain/entities/mission_entity.dart';

class MissionModel extends MissionEntity {
  const MissionModel({
    required super.id,
    required super.title,
    super.description,
    required super.status,
    required super.installationPricePerMeter,
    super.totalBudget,
    super.receivedAmount,
    super.currencyCode,
    super.startDate,
    super.endDate,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    final table = MissionsTable();
    return MissionModel(
      id: json[table.id] as int,
      title: json[table.title] as String,
      description: json[table.description] as String?,
      status: MissionStatusEnum.of(json[table.status] as String),
      installationPricePerMeter: (json[table.installationPricePerMeter] as num).toDouble(),
      totalBudget: (json[table.totalBudget] as num?)?.toDouble(),
      receivedAmount: (json[table.receivedAmount] as num?)?.toDouble(),
      currencyCode: json[table.currencyCode] as String? ?? 'YER',
      startDate: json[table.startDate] as String?,
      endDate: json[table.endDate] as String?,
      createdAt: json[table.createdAt] as String,
      updatedAt: json[table.updatedAt] as String,
      isDeleted: (json[table.isDeleted] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final table = MissionsTable();
    return {
      if (id != 0) table.id: id,
      table.title: title,
      table.description: description,
      table.status: status.name,
      table.installationPricePerMeter: installationPricePerMeter,
      table.totalBudget: totalBudget,
      table.receivedAmount: receivedAmount,
      table.currencyCode: currencyCode,
      table.startDate: startDate,
      table.endDate: endDate,
      table.createdAt: createdAt,
      table.updatedAt: updatedAt,
      table.isDeleted: isDeleted ? 1 : 0,
    };
  }

  factory MissionModel.fromEntity(MissionEntity entity) {
    return MissionModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      installationPricePerMeter: entity.installationPricePerMeter,
      totalBudget: entity.totalBudget,
      receivedAmount: entity.receivedAmount,
      currencyCode: entity.currencyCode,
      startDate: entity.startDate,
      endDate: entity.endDate,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  MissionModel copyWith({
    int? id,
    String? title,
    String? description,
    MissionStatusEnum? status,
    double? installationPricePerMeter,
    double? totalBudget,
    double? receivedAmount,
    String? currencyCode,
    String? startDate,
    String? endDate,
    String? createdAt,
    String? updatedAt,
    bool? isDeleted,
  }) {
    return MissionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      installationPricePerMeter: installationPricePerMeter ?? this.installationPricePerMeter,
      totalBudget: totalBudget ?? this.totalBudget,
      receivedAmount: receivedAmount ?? this.receivedAmount,
      currencyCode: currencyCode ?? this.currencyCode,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
