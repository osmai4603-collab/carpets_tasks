import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/enums/media_type_enum.dart';
import '../../../../init_dependencies.dart';
import '../../domain/entities/media_entity.dart';
import '../cubit/media_cubit.dart';
import '../cubit/media_state.dart';

class MediaGalleryPage extends StatelessWidget {
  final int mosqueId;
  final String mosqueName;

  const MediaGalleryPage({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MediaCubit>(
      create: (context) => sl<MediaCubit>()..fetchMosqueMedia(mosqueId),
      child: MediaGalleryView(mosqueId: mosqueId, mosqueName: mosqueName),
    );
  }
}

class MediaGalleryView extends StatefulWidget {
  final int mosqueId;
  final String mosqueName;

  const MediaGalleryView({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
  });

  @override
  State<MediaGalleryView> createState() => _MediaGalleryViewState();
}

class _MediaGalleryViewState extends State<MediaGalleryView> {
  int _activeSegmentIndex = 0; // 0: All, 1: Images, 2: Videos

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
          icon: const Icon(AppIcons.back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(AppIcons.add, color: colors.primary),
            onPressed: () => _showAddMediaDialog(context),
          ),
        ],
      ),
      body: BlocListener<MediaCubit, MediaState>(
        listener: (context, state) {
          if (state is MediaOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.primary,
              ),
            );
            context.read<MediaCubit>().fetchMosqueMedia(widget.mosqueId);
          } else if (state is MediaError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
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
                        'الكل',
                        _activeSegmentIndex == 0,
                        totalCount,
                        0,
                      ),
                      _buildSegmentTab(
                        'الصور',
                        _activeSegmentIndex == 1,
                        imagesCount,
                        1,
                      ),
                      _buildSegmentTab(
                        'الفيديو',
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
                    return Center(child: Text(state.message));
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
                            const Text(
                              'لا توجد وثائق وسائط بعد.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacing.verticalSpaceSmall,
                            const Text(
                              'اضغط على زر الإضافة (+) لتوثيق أعمال المسجد بالصور أو الفيديو.',
                              style: TextStyle(
                                color: Colors.grey,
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

                        // Mock status labels based on caption length
                        String statusLabel = 'بانتظار المراجعة';
                        Color statusColor = colors.secondary;
                        if (item.caption.contains('مقبول') ||
                            item.caption.contains('تم') ||
                            item.caption.length > 15) {
                          statusLabel = 'معتمد';
                          statusColor = colors.primary;
                        } else if (item.caption.contains('ملاحظة') ||
                            item.caption.contains('تعديل')) {
                          statusLabel = 'ملحوظة فنية';
                          statusColor = colors.error;
                        }

                        return Container(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadius.mediumBorderRadius,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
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
                                      _buildMediaThumbnail(item, colors),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor,
                                            borderRadius:
                                                AppRadius.borderRadiusMedium,
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        left: 8,
                                        child: GestureDetector(
                                          onTap: () {
                                            context
                                                .read<MediaCubit>()
                                                .deleteMedia(item.id);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              AppIcons.delete,
                                              color: Colors.white,
                                              size: 14,
                                            ),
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
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 10,
                                          ),
                                        ),
                                        Icon(
                                          isImage
                                              ? AppIcons.camera
                                              : AppIcons.video,
                                          size: 14,
                                          color: Colors.grey,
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
    // If it's a web URL
    if (item.filePath.startsWith('http')) {
      return Image.network(
        item.filePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholderThumbnail(item, colors),
      );
    }

    // Fallback: A super gorgeous visual design with a premium gradient representing the media!
    return _buildPlaceholderThumbnail(item, colors);
  }

  Widget _buildPlaceholderThumbnail(MediaEntity item, ColorScheme colors) {
    final isImage = item.type == MediaTypeEnum.image;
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
              color: Colors.white.withValues(alpha: 0.8),
              size: 40,
            ),
            Spacing.verticalSpaceTiny,
            Text(
              isImage ? 'صورة توثيقية' : 'مقطع فيديو',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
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
              : Colors.transparent,
          borderRadius: AppRadius.borderRadiusLarge,
        ),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive ? colors.primary : Colors.grey,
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
                  color: isActive ? Colors.white : Colors.grey,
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

  void _showAddMediaDialog(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);
    final captionController = TextEditingController();
    MediaTypeEnum selectedType = MediaTypeEnum.image;
    String mockPath =
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500';

    showDialog(
      context: context,
      builder: (dialContext) {
        return StatefulBuilder(
          builder: (stContext, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mediumBorderRadius,
              ),
              title: const Text(
                'توثيق عمل جديد',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ChoiceChip(
                        label: const Text('صورة'),
                        selected: selectedType == MediaTypeEnum.image,
                        onSelected: (selected) {
                          if (selected) {
                            setStateDialog(() {
                              selectedType = MediaTypeEnum.image;
                              mockPath =
                                  'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500';
                            });
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('فيديو'),
                        selected: selectedType == MediaTypeEnum.video,
                        onSelected: (selected) {
                          if (selected) {
                            setStateDialog(() {
                              selectedType = MediaTypeEnum.video;
                              mockPath =
                                  'https://www.w3schools.com/html/mov_bbb.mp4';
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  Spacing.verticalSpaceSmall,
                  TextField(
                    controller: captionController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة / وصف التوثيق',
                      hintText: 'مثال: تم إكمال فرد السجاد بنجاح',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialContext).pop(),
                  child: Text(
                    localization.cancel,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final media = MediaEntity(
                      id: 0,
                      mosqueId: widget.mosqueId,
                      type: selectedType,
                      filePath: mockPath,
                      caption: captionController.text.trim().isEmpty
                          ? 'توثيق ميداني لأعمال الفرش'
                          : captionController.text.trim(),
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      isDeleted: false,
                    );

                    context.read<MediaCubit>().addMedia(media);
                    Navigator.of(dialContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                  ),
                  child: Text(
                    localization.confirm,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
