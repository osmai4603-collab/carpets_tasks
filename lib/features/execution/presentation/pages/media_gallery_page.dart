import 'dart:io';

import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/enums/media_type_enum.dart';
import '../../../../init_dependencies.dart';
import '../../data/services/media_capture_service.dart';
import '../../data/services/media_storage_service.dart';
import '../../domain/entities/media_entity.dart';
import '../cubit/media_cubit.dart';
import '../cubit/media_state.dart';

class MediaGalleryPage extends StatelessWidget {
  final int mosqueId;
  final String mosqueName;
  final int missionTaskId;
  final int taskNumber;

  const MediaGalleryPage({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.missionTaskId,
    required this.taskNumber,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MediaCubit>(
      create: (context) =>
          sl<MediaCubit>()
            ..fetchMosqueMedia(mosqueId, missionTaskId: missionTaskId),
      child: MediaGalleryView(
        mosqueId: mosqueId,
        mosqueName: mosqueName,
        missionTaskId: missionTaskId,
        taskNumber: taskNumber,
      ),
    );
  }
}

class MediaGalleryView extends StatefulWidget {
  final int mosqueId;
  final String mosqueName;
  final int missionTaskId;
  final int taskNumber;

  const MediaGalleryView({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.missionTaskId,
    required this.taskNumber,
  });

  @override
  State<MediaGalleryView> createState() => _MediaGalleryViewState();
}

class _MediaGalleryViewState extends State<MediaGalleryView> {
  int _activeSegmentIndex = 0;
  bool _isPickingMedia = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recoverLostMedia();
    });
  }

  Future<void> _recoverLostMedia() async {
    if (!mounted || _isPickingMedia) return;
    setState(() => _isPickingMedia = true);
    try {
      final captured = await sl<MediaCaptureService>().retrieveLostMedia();
      if (captured != null && mounted) {
        await _saveCapturedMedia(captured);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          '${AppLocalizations.of(context).mediaPickerFailed}\n$error',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingMedia = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Text(
          localization.mediaGalleryTitle,
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(AppIcons.back, color: colors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(AppIcons.add, color: colors.primary),
            onPressed: _isPickingMedia ? null : _showAddMediaDialog,
          ),
        ],
      ),
      body: BlocListener<MediaCubit, MediaState>(
        listener: (context, state) {
          if (state is MediaOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_localizedMessage(state.message)),
                backgroundColor: colors.primary,
              ),
            );
            context.read<MediaCubit>().fetchMosqueMedia(
              widget.mosqueId,
              missionTaskId: widget.missionTaskId,
            );
          } else if (state is MediaError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.localizedMessageKey == null
                      ? state.message
                      : '${_localizedMessage(state.localizedMessageKey!)}\n'
                            '${state.message}',
                ),
                backgroundColor: colors.error,
              ),
            );
          }
        },
        child: Column(
          children: [
            // Mosque Name Banner
            Container(
              width: double.infinity,
              padding: Spacing.mediumPadding,
              color: colors.primary.withValues(alpha: 0.08),
              child: Row(
                children: [
                  Icon(AppIcons.mosque, color: colors.primary),
                  Spacing.horizontalSpaceMedium,
                  Text(
                    widget.mosqueName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Segmented Filter Bar
            BlocBuilder<MediaCubit, MediaState>(
              builder: (context, state) {
                int totalCount = 0;
                int imagesCount = 0;
                int videosCount = 0;

                if (state is MediaLoaded) {
                  totalCount = state.mediaList.length;
                  imagesCount = state.mediaList
                      .where((m) => m.type == MediaTypeEnum.image)
                      .length;
                  videosCount = state.mediaList
                      .where((m) => m.type == MediaTypeEnum.video)
                      .length;
                }

                return Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: Spacing.small,
                    horizontal: Spacing.medium,
                  ),
                  color: colors.surface,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSegmentTab(
                        localization.mediaGalleryAll,
                        _activeSegmentIndex == 0,
                        totalCount,
                        0,
                      ),
                      _buildSegmentTab(
                        localization.mediaGalleryImages,
                        _activeSegmentIndex == 1,
                        imagesCount,
                        1,
                      ),
                      _buildSegmentTab(
                        localization.mediaGalleryVideos,
                        _activeSegmentIndex == 2,
                        videosCount,
                        2,
                      ),
                    ],
                  ),
                );
              },
            ),

            // Photos & Videos Grid
            Expanded(
              child: BlocBuilder<MediaCubit, MediaState>(
                builder: (context, state) {
                  if (state is MediaLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is MediaError) {
                    return Center(
                      child: Text(
                        state.localizedMessageKey == null
                            ? state.message
                            : '${_localizedMessage(state.localizedMessageKey!)}'
                                  '\n${state.message}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  } else if (state is MediaLoaded) {
                    final allItems = state.mediaList;
                    final filteredItems = allItems.where((item) {
                      if (_activeSegmentIndex == 1) {
                        return item.type == MediaTypeEnum.image;
                      } else if (_activeSegmentIndex == 2) {
                        return item.type == MediaTypeEnum.video;
                      }
                      return true;
                    }).toList();

                    if (filteredItems.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              AppIcons.camera,
                              size: 64,
                              color: colors.secondary.withValues(alpha: 0.4),
                            ),
                            Spacing.verticalSpaceMedium,
                            Text(
                              localization.mediaEmptyTitle,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacing.verticalSpaceSmall,
                            Text(
                              localization.mediaEmptyBody,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: Spacing.mediumPadding,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: Spacing.medium,
                            mainAxisSpacing: Spacing.medium,
                            childAspectRatio: 0.8,
                          ),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        final isImage = item.type == MediaTypeEnum.image;

                        return Container(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadius.mediumBorderRadius,
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow.withValues(alpha: 0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Photo Image
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(Spacing.medium),
                                    topRight: Radius.circular(Spacing.medium),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Material(
                                        color: colors.surface.withValues(
                                          alpha: 0,
                                        ),
                                        child: InkWell(
                                          onTap: () => _openMedia(item),
                                          child: _buildMediaThumbnail(
                                            item,
                                            colors,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        left: 8,
                                        child: IconButton(
                                          onPressed: () =>
                                              _confirmDeleteMedia(item),
                                          style: IconButton.styleFrom(
                                            backgroundColor: colors.inverseSurface
                                              .withValues(alpha: 0.54),
                                            foregroundColor:
                                              colors.onInverseSurface,
                                            minimumSize: const Size(32, 32),
                                            padding: const EdgeInsets.all(6),
                                          ),
                                          icon: const Icon(
                                            AppIcons.delete,
                                            size: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Caption & Date Info
                              Padding(
                                padding: Spacing.smallPadding,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.caption,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: colors.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Spacing.verticalSpaceTiny,
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        ),
                                        Icon(
                                          isImage
                                              ? AppIcons.camera
                                              : AppIcons.video,
                                          size: 14,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaThumbnail(MediaEntity item, ColorScheme colors) {
    if (item.type == MediaTypeEnum.video) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildPlaceholderThumbnail(item, colors),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.inverseSurface.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.play_circle_fill,
                  color: colors.onInverseSurface,
                  size: 52,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return item.filePath.startsWith('http')
        ? Image.network(
            item.filePath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholderThumbnail(item, colors),
          )
        : Image.file(
            File(item.filePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholderThumbnail(item, colors),
          );
  }

  Widget _buildPlaceholderThumbnail(MediaEntity item, ColorScheme colors) {
    final isImage = item.type == MediaTypeEnum.image;
    final localization = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary.withValues(alpha: 0.8),
            colors.secondary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isImage ? AppIcons.image : AppIcons.video,
              color: colors.onPrimary,
              size: 40,
            ),
            Spacing.verticalSpaceTiny,
            Text(
              isImage
                  ? localization.mediaTypeImage
                  : localization.mediaTypeVideo,
              style: TextStyle(
                color: colors.onPrimary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentTab(String title, bool isActive, int count, int index) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeSegmentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? colors.primary.withValues(alpha: 0.1)
              : colors.surface.withValues(alpha: 0),
          borderRadius: AppRadius.borderRadiusLarge,
        ),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive ? colors.primary : colors.onSurfaceVariant,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Spacing.horizontalSpaceTiny,
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isActive
                    ? colors.primary
                    : colors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isActive ? colors.onPrimary : colors.onSurfaceVariant,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _localizedMessage(String key) {
    final localization = AppLocalizations.of(context);
    return switch (key) {
      'mediaAddedSuccess' => localization.mediaAddedSuccess,
      'mediaDeletedSuccess' => localization.mediaDeletedSuccess,
      'mediaInsufficientStorage' => localization.mediaInsufficientStorage,
      'mediaSaveFailed' => localization.mediaSaveFailed,
      'mediaDeleteFailed' => localization.mediaDeleteFailed,
      'mediaPickerFailed' => localization.mediaPickerFailed,
      _ => key,
    };
  }

  void _showMessage(String message, {required bool isError}) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colors.error : colors.primary,
      ),
    );
  }

  Future<void> _confirmDeleteMedia(MediaEntity media) async {
    final localization = AppLocalizations.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.deleteMediaTitle),
        content: Text(localization.deleteMediaConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.confirm),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) {
      await context.read<MediaCubit>().deleteMedia(media);
    }
  }

  Future<void> _openMedia(MediaEntity media) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: media.type == MediaTypeEnum.video
            ? _MediaVideoPlayer(media: media)
            : InteractiveViewer(
                child: media.filePath.startsWith('http')
                    ? Image.network(media.filePath)
                    : Image.file(File(media.filePath)),
              ),
      ),
    );
  }

  Future<void> _showAddMediaDialog() async {
    final localization = AppLocalizations.of(context);
    final captionController = TextEditingController();
    MediaTypeEnum selectedType = MediaTypeEnum.image;
    _MediaCaptureSelection? selection;
    try {
      selection = await showDialog<_MediaCaptureSelection>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mediumBorderRadius,
            ),
            title: Text(localization.addFieldMediaTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: Spacing.small,
                  children: [
                    ChoiceChip(
                      label: Text(localization.mediaTypeImage),
                      selected: selectedType == MediaTypeEnum.image,
                      onSelected: (selected) {
                        if (selected) {
                          setStateDialog(
                            () => selectedType = MediaTypeEnum.image,
                          );
                        }
                      },
                    ),
                    ChoiceChip(
                      label: Text(localization.mediaTypeVideo),
                      selected: selectedType == MediaTypeEnum.video,
                      onSelected: (selected) {
                        if (selected) {
                          setStateDialog(
                            () => selectedType = MediaTypeEnum.video,
                          );
                        }
                      },
                    ),
                  ],
                ),
                Spacing.verticalSpaceSmall,
                TextField(
                  controller: captionController,
                  decoration: InputDecoration(
                    labelText: localization.mediaCaptionLabel,
                    hintText: localization.mediaCaptionHint,
                  ),
                ),
                Spacing.verticalSpaceSmall,
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: Spacing.small,
                  runSpacing: Spacing.small,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(dialogContext).pop(
                        _MediaCaptureSelection(
                          type: selectedType,
                          source: MediaCaptureSource.camera,
                          caption: captionController.text.trim(),
                        ),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(
                        selectedType == MediaTypeEnum.image
                            ? localization.takePhoto
                            : localization.recordVideo,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(dialogContext).pop(
                        _MediaCaptureSelection(
                          type: selectedType,
                          source: MediaCaptureSource.gallery,
                          caption: captionController.text.trim(),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(localization.chooseFromGallery),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(localization.cancel),
              ),
            ],
          ),
        ),
      );
    } finally {
      captionController.dispose();
    }

    if (selection == null || !mounted) return;
    final now = DateTime.now();
    final date = DateFormat('yMd', localization.localeName).format(now);
    final request = MediaCaptureRequest(
      mosqueId: widget.mosqueId,
      mosqueName: widget.mosqueName,
      missionTaskId: widget.missionTaskId,
      taskNumber: widget.taskNumber,
      type: selection.type,
      caption: selection.caption,
      watermark: localization.watermarkFormat(
        date,
        widget.mosqueName,
        widget.taskNumber,
      ),
      captureToken: sl<MediaStorageService>().createCaptureToken(),
    );

    setState(() => _isPickingMedia = true);
    try {
      final captured = await sl<MediaCaptureService>().pickMedia(
        request: request,
        source: selection.source,
      );
      if (captured != null && mounted) {
        await _saveCapturedMedia(captured);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          '${localization.mediaPickerFailed}\n$error',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingMedia = false);
    }
  }

  Future<void> _saveCapturedMedia(CapturedMedia captured) async {
    await context.read<MediaCubit>().addPickedMedia(captured);
    await sl<MediaCaptureService>().clearPendingCapture();
  }
}

class _MediaCaptureSelection {
  final MediaTypeEnum type;
  final MediaCaptureSource source;
  final String caption;

  const _MediaCaptureSelection({
    required this.type,
    required this.source,
    required this.caption,
  });
}

class _MediaVideoPlayer extends StatefulWidget {
  final MediaEntity media;

  const _MediaVideoPlayer({required this.media});

  @override
  State<_MediaVideoPlayer> createState() => _MediaVideoPlayerState();
}

class _MediaVideoPlayerState extends State<_MediaVideoPlayer> {
  late final VideoPlayerController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    final path = widget.media.filePath;
    _controller = path.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(path))
        : VideoPlayerController.file(File(path));
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await _controller.initialize();
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    if (_error != null) {
      return Padding(
        padding: Spacing.mediumPadding,
        child: Text(
          '${localization.mediaUnavailable}\n$_error',
          textAlign: TextAlign.center,
        ),
      );
    }
    if (!_controller.value.isInitialized) {
      return const Padding(
        padding: Spacing.largePadding,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: Spacing.mediumPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          VideoProgressIndicator(_controller, allowScrubbing: true),
          IconButton(
            onPressed: () {
              setState(() {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              });
            },
            icon: Icon(
              _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
            ),
          ),
        ],
      ),
    );
  }
}
