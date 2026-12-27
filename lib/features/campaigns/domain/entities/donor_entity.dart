import 'package:equatable/equatable.dart';

class DonorEntity extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const DonorEntity({
    required this.id,
    required this.name,
    required this.phone,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        notes,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
