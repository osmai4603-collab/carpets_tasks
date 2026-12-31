import 'package:equatable/equatable.dart';
import '../../domain/entities/media_entity.dart';

abstract class MediaState extends Equatable {
  const MediaState();

  @override
  List<Object?> get props => [];
}

class MediaInitial extends MediaState {}

class MediaLoading extends MediaState {}

class MediaLoaded extends MediaState {
  final List<MediaEntity> mediaList;

  const MediaLoaded({required this.mediaList});

  @override
  List<Object?> get props => [mediaList];
}

class MediaOperationSuccess extends MediaState {
  final String message;

  const MediaOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class MediaError extends MediaState {
  final String message;
  final String? localizedMessageKey;

  const MediaError({required this.message, this.localizedMessageKey});

  @override
  List<Object?> get props => [message, localizedMessageKey];
}
