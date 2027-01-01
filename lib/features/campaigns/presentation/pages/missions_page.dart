import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_sizes.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/core/widgets/app_form_page.dart'
    show AppFormPage, AppFormSection, AppNumericFormField;
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_state.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/cost_estimate_page.dart'
    show CostEstimateRouteArgs;
import 'package:carpets_tasks/features/finances/presentation/pages/settlement_ledger_page.dart'
    show SettlementLedgerRouteArgs;
import 'package:carpets_tasks/features/execution/presentation/pages/mission_tasks_page.dart'
    show MissionTasksRouteArgs;
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/core/widgets/currency_selector.dart';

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

  bool _isActiveMission(MissionEntity mission) =>
      mission.status is SurveyingMissionStatus ||
      mission.status is EstimatingMissionStatus ||
      mission.status is ExecutingMissionStatus ||
      mission.status is ApprovedMissionStatus ||
      mission.status is PurchasingMissionStatus ||
      mission.status is SettlingMissionStatus;

  Color _getStatusColor(MissionStatusEnum status, ColorScheme colors) {
    if (status is SurveyingMissionStatus) {
      return colors.tertiary;
    } else if (status is EstimatingMissionStatus) {
      return colors.error.withValues(alpha: 0.85);
    } else if (status is PendingApprovalMissionStatus) {
      return colors.secondary.withValues(alpha: 0.85);
    } else if (status is ApprovedMissionStatus) {
      return colors.secondary;
    } else if (status is PurchasingMissionStatus) {
      return colors.tertiary.withValues(alpha: 0.85);
    } else if (status is ExecutingMissionStatus) {
      return colors.primary;
    } else if (status is SettlingMissionStatus) {
      return colors.primaryContainer;
    } else if (status is CompletedMissionStatus) {
      return colors.primary;
    } else {
      return colors.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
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
        actions: [
          IconButton(
            tooltip: localization.donorOpenManagementTooltip,
            icon: const Icon(AppIcons.donors),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRouteKeys.donors);
            },
          ),
        ],
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(AppIcons.back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-campaign-button'),
        onPressed: () => _showMissionForm(),
        icon: const Icon(Icons.add),
        label: Text(localization.addCampaignButton),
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
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is MissionsError) {
                    return _buildErrorWidget(
                      state.message,
                      colors,
                      localization,
                    );
                  } else if (state is MissionsLoaded) {
                    var filteredMissions = state.missions
                        .where((m) {
                          // Apply Filter Segment
                          if (_selectedFilterIndex == 1) {
                            return _isActiveMission(m);
                          } else if (_selectedFilterIndex == 2) {
                            // Planned
                            return m.status is PendingApprovalMissionStatus;
                          } else if (_selectedFilterIndex == 3) {
                            // Completed
                            return m.status is CompletedMissionStatus;
                          }
                          return true; // All
                        })
                        .where((m) {
                          // Apply Search Query
                          if (_searchQuery.isEmpty) return true;
                          final query = _searchQuery.toLowerCase();
                          return m.title.toLowerCase().contains(query) ||
                              (m.description?.toLowerCase().contains(query) ??
                                  false);
                        })
                        .toList();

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
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.medium,
                        ),
                        itemCount: filteredMissions.length,
                        itemBuilder: (context, index) {
                          final mission = filteredMissions[index];
                          return _buildMissionCard(
                            mission,
                            localization,
                            colors,
                          );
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

  Widget _buildResourceOverviewHeader(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return BlocBuilder<MissionsCubit, MissionsState>(
      builder: (context, state) {
        if (state is MissionsLoading || state is MissionsInitial) {
          return const SizedBox.shrink();
        }
        if (state is MissionsError) return const SizedBox.shrink();
        if (state is! MissionsLoaded) return const SizedBox.shrink();

        final missions = state.missions
            .where((mission) => !mission.isDeleted)
            .toList();
        final activeMissionsCount = missions.where(_isActiveMission).length;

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
              Text(
                localization.resourceOverview,
                style: AppTextTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacing.verticalSpaceMedium,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryMetric(
                    localization.totalCampaignsLabel,
                    missions.length.toString(),
                    colors.primary,
                  ),
                  _buildSummaryMetric(
                    localization.activeMissionsLabel,
                    activeMissionsCount.toString(),
                    colors.secondary,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryMetric(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Spacing.horizontalSpaceSmall,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextTheme.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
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

  Widget _buildSearchAndFiltersRow(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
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
                      hintStyle: AppTextTheme.bodyMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      prefixIcon: Icon(
                        AppIcons.search,
                        color: colors.onSurfaceVariant,
                      ),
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
                _buildFilterChip(
                  localization.allCampaignsFilter,
                  _selectedFilterIndex == 0,
                  0,
                  colors,
                ),
                _buildFilterChip(
                  localization.activeNow,
                  _selectedFilterIndex == 1,
                  1,
                  colors,
                ),
                _buildFilterChip(
                  localization.planned,
                  _selectedFilterIndex == 2,
                  2,
                  colors,
                ),
                _buildFilterChip(
                  localization.completed,
                  _selectedFilterIndex == 3,
                  3,
                  colors,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String text,
    bool isSelected,
    int index,
    ColorScheme colors,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilterIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(left: Spacing.small),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.medium,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          borderRadius: AppRadius.borderRadiusLarge,
          border: Border.all(
            color: isSelected ? colors.primary : colors.outline,
          ),
        ),
        child: Text(
          text,
          style: AppTextTheme.labelMedium.copyWith(
            color: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildMissionCard(
    MissionEntity mission,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final statusColor = _getStatusColor(mission.status, colors);
    final statusText = mission.status.displayName(localization);

    // Calculate budget progress
    final double budgetProgress =
        (mission.receivedAmount ?? 0.0) / (mission.totalBudget ?? 1.0);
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
            border: Border(right: BorderSide(color: statusColor, width: 4)),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.08),
                        borderRadius: AppRadius.borderRadiusMedium,
                      ),
                      child: Text(
                        statusText,
                        style: AppTextTheme.labelSmall.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceSmall,
                // Description
                if (mission.description != null &&
                    mission.description!.isNotEmpty) ...[
                  Text(
                    mission.description!,
                    style: AppTextTheme.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Spacing.verticalSpaceMedium,
                ],
                Spacing.verticalSpaceMedium,
                // Budget progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.budgetProgress,
                      style: AppTextTheme.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      budgetProgress >= 1.0
                          ? localization.fundingComplete
                          : '$progressPercent%',
                      style: AppTextTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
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
                    backgroundColor: colors.surfaceContainerLow,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  ),
                ),
                if (mission.startDate != null || mission.endDate != null) ...[
                  Spacing.verticalSpaceMedium,
                  Row(
                    children: [
                      Icon(
                        AppIcons.calendar,
                        color: colors.onSurfaceVariant,
                        size: 14,
                      ),
                      Spacing.horizontalSpaceSmall,
                      Text(
                        localization.campaignPeriodLabel(
                          mission.startDate ?? '?',
                          mission.endDate ?? '?',
                        ),
                        style: AppTextTheme.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
                Spacing.verticalSpaceMedium,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      key: ValueKey('edit-campaign-${mission.id}'),
                      tooltip: localization.editCampaignTooltip,
                      onPressed: () => _showMissionForm(mission: mission),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      key: ValueKey('delete-campaign-${mission.id}'),
                      tooltip: localization.deleteCampaignTooltip,
                      onPressed: () => _confirmDeleteMission(mission),
                      icon: Icon(Icons.delete_outline, color: colors.error),
                    ),
                  ],
                ),
                // Actions
                OutlinedButton.icon(
                  key: ValueKey('cost-estimate-${mission.id}'),
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouteKeys.costEstimate,
                      arguments: CostEstimateRouteArgs(
                        missionId: mission.id,
                        missionTitle: mission.title,
                      ),
                    );
                  },
                  icon: const Icon(Icons.calculate_outlined),
                  label: Text(localization.costEstimationTitle),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      AppSizes.smallButtonHeight,
                    ),
                  ),
                ),
                Spacing.verticalSpaceSmall,
                OutlinedButton.icon(
                  key: ValueKey('settlement-ledger-${mission.id}'),
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouteKeys.settlementLedger,
                      arguments: SettlementLedgerRouteArgs(
                        missionId: mission.id,
                        campaignName: mission.title,
                      ),
                    );
                  },
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: Text(localization.settlementLedgerTitle),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      AppSizes.smallButtonHeight,
                    ),
                  ),
                ),
                Spacing.verticalSpaceSmall,
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouteKeys.missionTasks,
                      arguments: MissionTasksRouteArgs(
                        missionId: mission.id,
                        campaignName: mission.title,
                      ),
                    );
                  },
                  icon: Icon(AppIcons.arrowForward, size: AppSizes.iconSmall),
                  label: Text(localization.manageCampaign),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    elevation: 0,
                    minimumSize: const Size(
                      double.infinity,
                      AppSizes.smallButtonHeight,
                    ),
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

  Future<void> _showMissionForm({MissionEntity? mission}) async {
    final result = await Navigator.of(
      context,
    ).pushNamed<MissionEntity>(AppRouteKeys.missionForm, arguments: mission);
    if (!mounted || result == null) return;

    final cubit = context.read<MissionsCubit>();
    if (mission == null) {
      await cubit.addMission(result);
    } else {
      await cubit.updateMission(result);
    }
  }

  Future<void> _confirmDeleteMission(MissionEntity mission) async {
    final localization = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.deleteCampaignTitle),
        content: Text(localization.deleteCampaignConfirmation(mission.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancelButton),
          ),
          FilledButton(
            key: ValueKey('confirm-delete-campaign-${mission.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.deleteButton),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await context.read<MissionsCubit>().deleteMission(mission.id);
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

  Widget _buildErrorWidget(
    String error,
    ColorScheme colors,
    AppLocalizations localization,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: colors.error, size: 48),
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
              child: Text(localization.retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class MissionFormPage extends StatefulWidget {
  final MissionEntity? mission;

  const MissionFormPage({super.key, this.mission});

  @override
  State<MissionFormPage> createState() => _MissionFormPageState();
}

class _MissionFormPageState extends State<MissionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _budgetController;
  late MissionStatusEnum _status;
  late String _currencyCode;

  @override
  void initState() {
    super.initState();
    final mission = widget.mission;
    _titleController = TextEditingController(text: mission?.title ?? '');
    _descriptionController = TextEditingController(
      text: mission?.description ?? '',
    );
    _budgetController = TextEditingController(
      text: mission?.totalBudget?.toString() ?? '',
    );
    _status = mission?.status ?? MissionStatusEnum.pendingApproval;
    _currencyCode = mission?.currencyCode ?? 'YER';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final mission = widget.mission;
    final budgetText = _budgetController.text.trim();
    final now = DateTime.now().toIso8601String();
    Navigator.of(context).pop(
      MissionEntity(
        id: mission?.id ?? 0,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        status: _status,
        installationPricePerMeter: mission?.installationPricePerMeter ?? 0,
        totalBudget: budgetText.isEmpty ? null : double.parse(budgetText),
        receivedAmount: mission?.receivedAmount,
        currencyCode: _currencyCode,
        startDate: mission?.startDate,
        endDate: mission?.endDate,
        createdAt: mission?.createdAt ?? now,
        updatedAt: now,
        isDeleted: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final mission = widget.mission;

    return AppFormPage(
      title: mission == null
          ? localization.addMissionTitle
          : localization.editMissionTitle,
      formKey: _formKey,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: _save,
      children: [
        AppFormSection(
          title: localization.missionDetailsTitle,
          child: Column(
            children: [
              TextFormField(
                key: const ValueKey('campaign-title-field'),
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: localization.campaignTitleLabel,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.campaignTitleRequired
                    : null,
              ),
              TextFormField(
                key: const ValueKey('campaign-description-field'),
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: localization.campaignDescriptionLabel,
                ),
                minLines: 1,
                maxLines: 3,
              ),
              AppNumericFormField(
                key: const ValueKey('campaign-budget-field'),
                controller: _budgetController,
                label: localization.campaignBudgetLabel,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final budget = double.tryParse(text);
                  if (budget == null || !budget.isFinite || budget < 0) {
                    return localization.campaignBudgetInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CurrencySelector(
                value: _currencyCode,
                onChanged: (currencyCode) {
                  setState(() => _currencyCode = currencyCode);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MissionStatusEnum>(
                key: const ValueKey('campaign-status-field'),
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: localization.statusLabel,
                ),
                items: MissionStatusEnum.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName(localization)),
                      ),
                    )
                    .toList(),
                onChanged: (status) {
                  if (status != null) setState(() => _status = status);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
