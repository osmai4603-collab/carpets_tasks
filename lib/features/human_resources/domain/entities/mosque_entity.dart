import 'package:equatable/equatable.dart';

class MosqueEntity extends Equatable {
  final int? id;
  final String name;
  final String city;
  final String district;
  final String? village;
  final double? latitude;
  final double? longitude;
  final String imamName;
  final String imamPhone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const MosqueEntity({
    this.id,
    required this.name,
    required this.city,
    required this.district,
    this.village,
    this.latitude,
    this.longitude,
    required this.imamName,
    required this.imamPhone,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  MosqueEntity copyWith({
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
    return MosqueEntity(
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

  @override
  List<Object?> get props => [
    id,
    name,
    city,
    district,
    village,
    latitude,
    longitude,
    imamName,
    imamPhone,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
