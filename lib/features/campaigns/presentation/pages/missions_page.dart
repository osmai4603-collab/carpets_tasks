import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_sizes.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_state.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/mission_tasks_page.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';

class MissionsPage extends StatefulWidget {
  const MissionsPage({super.key});

  @override
  State<MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends State<MissionsPage> {
  int _selectedFilterIndex = 0; // 0: All, 1: Active, 2: Planned, 3: Completed
  String _searchQuery = '';
  bool _isAscending = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MissionsCubit>().fetchMissions();
    });
  }

  String _getRegion(String title) {
    if (title.contains('الباحة')) return 'منطقة الباحة';
    if (title.contains('مكة') || title.contains('الحرم')) return 'منطقة مكة المكرمة';
    if (title.contains('الرياض')) return 'منطقة الرياض';
    if (title.contains('المدينة')) return 'منطقة المدينة المنورة';
    if (title.contains('عسير') || title.contains('أبها')) return 'منطقة عسير';
    return 'المنطقة الغربية';
  }

  int _getMosqueCount(int id) {
    // Elegant deterministic count of mosques per campaign for display
    return (id * 3) % 7 + 3;
  }

  Color _getStatusColor(MissionStatusEnum status, ColorScheme colors) {
    if (status is PendingApprovalMissionStatus) {
      return Colors.orange;
    } else if (status is ApprovedMissionStatus) {
      return colors.secondary;
    } else if (status is PurchasingMissionStatus) {
      return Colors.amber;
    } else if (status is ExecutingMissionStatus) {
      return colors.primary;
    } else if (status is SettlingMissionStatus) {
      return Colors.indigo;
    } else if (status is CompletedMissionStatus) {
      return Colors.teal;
    } else {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(
          localization.campaignsListTitle,
          style: AppTextTheme.titleLarge.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colors.surface,
        elevation: 0.5,
        centerTitle: true,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(AppIcons.back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // Resource Stats Header Card
            _buildResourceOverviewHeader(localization, colors),

            // Search and Filters Segment
            _buildSearchAndFiltersRow(localization, colors),

            // Campaigns List Block
            Expanded(
              child: BlocBuilder<MissionsCubit, MissionsState>(
                builder: (context, state) {
                  if (state is MissionsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (state is MissionsError) {
                    return _buildErrorWidget(state.message, colors, localization);
                  } else if (state is MissionsLoaded) {
                    var filteredMissions = state.missions.where((m) {
                      // Apply Filter Segment
                      if (_selectedFilterIndex == 1) {
                        // Active Now
                        return m.status is ExecutingMissionStatus ||
                            m.status is ApprovedMissionStatus ||
                            m.status is PurchasingMissionStatus ||
                            m.status is SettlingMissionStatus;
                      } else if (_selectedFilterIndex == 2) {
                        // Planned
                        return m.status is PendingApprovalMissionStatus;
                      } else if (_selectedFilterIndex == 3) {
                        // Completed
                        return m.status is CompletedMissionStatus;
                      }
                      return true; // All
                    }).where((m) {
                      // Apply Search Query
                      if (_searchQuery.isEmpty) return true;
                      final query = _searchQuery.toLowerCase();
                      return m.title.toLowerCase().contains(query) ||
                          (m.description?.toLowerCase().contains(query) ?? false);
                    }).toList();

                    // Apply Sort Order (by Title or ID)
                    filteredMissions.sort((a, b) {
                      final comparison = a.title.compareTo(b.title);
                      return _isAscending ? comparison : -comparison;
                    });

                    if (filteredMissions.isEmpty) {
                      return _buildEmptyWidget(localization, colors);
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<MissionsCubit>().fetchMissions();
                      },
                      color: colors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
                        itemCount: filteredMissions.length,
                        itemBuilder: (context, index) {
                          final mission = filteredMissions[index];
                          return _buildMissionCard(mission, localization, colors);
                        },
                      ),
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

  Widget _buildResourceOverviewHeader(AppLocalizations localization, ColorScheme colors) {
    const double totalContracted = 15400.0;
    const double installed = 8200.0;
    const double preparing = 7200.0;

    return Container(
      width: double.infinity,
      margin: Spacing.mediumPadding,
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(Spacing.small),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(AppIcons.reports, color: colors.primary, size: AppSizes.iconMedium),
              ),
              Spacing.horizontalSpaceMedium,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.resourceOverview,
                      style: AppTextTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacing.verticalSpaceTiny,
                    Text(
                      localization.resourceOverviewDesc,
                      style: AppTextTheme.bodySmall.copyWith(
                        color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Spacing.verticalSpaceLarge,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildProgressMetric(
                localization.installedArea,
                '8,200',
                colors.primary,
                (installed / totalContracted),
              ),
              _buildProgressMetric(
                localization.underPreparation,
                '7,200',
                colors.secondary,
                (preparing / totalContracted),
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          // Premium Multi-segmented progress bar
          ClipRRect(
            borderRadius: AppRadius.borderRadiusMedium,
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: installed.toInt(),
                    child: Container(
                      color: colors.primary,
                    ),
                  ),
                  Expanded(
                    flex: preparing.toInt(),
                    child: Container(
                      color: colors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Spacing.verticalSpaceTiny,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'إجمالي التعاقد: 15,400 م²',
                style: AppTextTheme.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                'نسبة الإنجاز الإجمالية: 53%',
                style: AppTextTheme.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressMetric(String label, String value, Color color, double percentage) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        Spacing.horizontalSpaceSmall,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextTheme.bodySmall.copyWith(color: Colors.grey),
            ),
            Text(
              '$value م²',
              style: AppTextTheme.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchAndFiltersRow(AppLocalizations localization, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.mediumBorderRadius,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.02),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: localization.searchMissionHint,
                      hintStyle: AppTextTheme.bodyMedium.copyWith(color: Colors.grey),
                      prefixIcon: Icon(AppIcons.search, color: colors.onSurfaceVariant),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              Spacing.horizontalSpaceSmall,
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.mediumBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.02),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    _isAscending ? AppIcons.sort : Icons.sort_by_alpha,
                    color: colors.primary,
                  ),
                  tooltip: localization.sortLabel,
                  onPressed: () {
                    setState(() {
                      _isAscending = !_isAscending;
                    });
                  },
                ),
              ),
            ],
          ),
          Spacing.verticalSpaceSmall,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('الكل', _selectedFilterIndex == 0, 0, colors),
                _buildFilterChip(localization.activeNow, _selectedFilterIndex == 1, 1, colors),
                _buildFilterChip(localization.planned, _selectedFilterIndex == 2, 2, colors),
                _buildFilterChip(localization.completed, _selectedFilterIndex == 3, 3, colors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String text, bool isSelected, int index, ColorScheme colors) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilterIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(left: Spacing.small),
        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          borderRadius: AppRadius.borderRadiusLarge,
          border: Border.all(
            color: isSelected ? colors.primary : colors.surfaceContainerHighest,
          ),
        ),
        child: Text(
          text,
          style: AppTextTheme.labelMedium.copyWith(
            color: isSelected ? Colors.white : colors.onSurface.withValues(alpha: 0.7),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildMissionCard(MissionEntity mission, AppLocalizations localization, ColorScheme colors) {
    final statusColor = _getStatusColor(mission.status, colors);
    final statusText = mission.status.displayName(localization);
    final region = _getRegion(mission.title);
    final mosqueCount = _getMosqueCount(mission.id);

    // Calculate budget progress
    final double budgetProgress = (mission.receivedAmount ?? 0.0) / (mission.totalBudget ?? 1.0);
    final int progressPercent = (budgetProgress * 100).toInt().clamp(0, 100);

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.mediumBorderRadius,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: statusColor,
                width: 4,
              ),
            ),
          ),
          child: Padding(
            padding: Spacing.mediumPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        mission.title,
                        style: AppTextTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.08),
                        borderRadius: AppRadius.borderRadiusMedium,
                      ),
                      child: Text(
                        statusText,
                        style: AppTextTheme.labelSmall.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceSmall,
                // Description
                if (mission.description != null && mission.description!.isNotEmpty) ...[
                  Text(
                    mission.description!,
                    style: AppTextTheme.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Spacing.verticalSpaceMedium,
                ],
                // Info Section
                Row(
                  children: [
                    Icon(AppIcons.location, color: colors.secondary, size: 16),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      '${localization.coverageArea}: ',
                      style: AppTextTheme.bodySmall.copyWith(color: Colors.grey),
                    ),
                    Text(
                      region,
                      style: AppTextTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Icon(AppIcons.mosque, color: colors.secondary, size: 16),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      '${localization.mosquesCountLabel}: ',
                      style: AppTextTheme.bodySmall.copyWith(color: Colors.grey),
                    ),
                    Text(
                      '$mosqueCount مساجد',
                      style: AppTextTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceMedium,
                // Budget progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.budgetProgress,
                      style: AppTextTheme.bodySmall.copyWith(color: Colors.grey),
                    ),
                    Text(
                      budgetProgress >= 1.0 ? localization.fundingComplete : '$progressPercent%',
                      style: AppTextTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: budgetProgress >= 1.0 ? Colors.teal : colors.primary,
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceTiny,
                ClipRRect(
                  borderRadius: AppRadius.borderRadiusMedium,
                  child: LinearProgressIndicator(
                    value: budgetProgress,
                    minHeight: 6,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      budgetProgress >= 1.0 ? Colors.teal : colors.primary,
                    ),
                  ),
                ),
                if (mission.startDate != null || mission.endDate != null) ...[
                  Spacing.verticalSpaceMedium,
                  Row(
                    children: [
                      Icon(AppIcons.calendar, color: colors.onSurfaceVariant.withValues(alpha: 0.6), size: 14),
                      Spacing.horizontalSpaceSmall,
                      Text(
                        'الفترة: ${mission.startDate ?? "?"}  إلى  ${mission.endDate ?? "?"}',
                        style: AppTextTheme.bodySmall.copyWith(
                          color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
                Spacing.verticalSpaceMedium,
                // Actions
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MissionTasksPage(
                          missionId: mission.id,
                          campaignName: mission.title,
                        ),
                      ),
                    );
                  },
                  icon: Icon(AppIcons.arrowForward, size: AppSizes.iconSmall),
                  label: Text(localization.manageCampaign),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, AppSizes.smallButtonHeight),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.smllBorderRadius,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyWidget(AppLocalizations localization, ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.materials,
            size: 64,
            color: colors.primary.withValues(alpha: 0.2),
          ),
          Spacing.verticalSpaceMedium,
          Text(
            localization.noDataBody,
            style: AppTextTheme.bodyLarge.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error, ColorScheme colors, AppLocalizations localization) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: colors.error,
              size: 48,
            ),
            Spacing.verticalSpaceMedium,
            Text(
              error,
              textAlign: TextAlign.center,
              style: AppTextTheme.bodyMedium.copyWith(color: colors.error),
            ),
            Spacing.verticalSpaceMedium,
            ElevatedButton(
              onPressed: () {
                context.read<MissionsCubit>().fetchMissions();
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
