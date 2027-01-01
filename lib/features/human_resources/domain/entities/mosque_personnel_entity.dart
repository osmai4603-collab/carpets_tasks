import 'package:equatable/equatable.dart';

enum MosquePersonnelRole { imam, agent }

class MosquePersonnelEntity extends Equatable {
  final int? id;
  final int mosqueId;
  final MosquePersonnelRole role;
  final String name;
  final String? phone;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const MosquePersonnelEntity({
    this.id,
    required this.mosqueId,
    required this.role,
    required this.name,
    this.phone,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  MosquePersonnelEntity copyWith({
    int? id,
    int? mosqueId,
    MosquePersonnelRole? role,
    String? name,
    String? phone,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MosquePersonnelEntity(
      id: id ?? this.id,
      mosqueId: mosqueId ?? this.mosqueId,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [
    id,
    mosqueId,
    role,
    name,
    phone,
    notes,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
