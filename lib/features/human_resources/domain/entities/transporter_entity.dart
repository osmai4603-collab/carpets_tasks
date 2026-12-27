import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:equatable/equatable.dart';

class TransporterEntity extends Equatable {
  final int? id;
  final String name;
  final String phone;
  final TransporterTypeEnum type;
  final String? routes;
  final String? address;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const TransporterEntity({
    this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.routes,
    this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    type,
    routes,
    address,
    notes,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
