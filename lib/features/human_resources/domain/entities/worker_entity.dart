import 'package:equatable/equatable.dart';

class WorkerEntity extends Equatable {
  final int? id;
  final String name;
  final String phone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  const WorkerEntity({
    this.id,
    required this.name,
    required this.phone,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  WorkerEntity copyWith({
    int? id,
    String? name,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return WorkerEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, createdAt, updatedAt, isDeleted];
}
