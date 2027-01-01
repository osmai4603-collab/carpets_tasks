import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/core/localization/app_localization_messages.dart';
import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/core/widgets/app_form_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/enums/mosque_task_status.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../init_dependencies.dart';
import '../../../human_resources/presentation/cubit/mosques_cubit.dart';
import '../../../human_resources/presentation/cubit/mosques_state.dart';
import '../../domain/entities/mission_task_entity.dart';
import '../cubit/mission_tasks_cubit.dart';
import '../cubit/mission_tasks_state.dart';
import '../widgets/route_order_section.dart';
import 'task_details_page.dart' show TaskDetailsRouteArgs;

class MissionTasksPage extends StatelessWidget {
  final int missionId;
  final String campaignName;

  const MissionTasksPage({
    super.key,
    required this.missionId,
    required this.campaignName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MissionTasksCubit>(
          create: (context) =>
              sl<MissionTasksCubit>()
                ..fetchMissionTasks(missionId, limit: null),
        ),
        BlocProvider<MosquesCubit>(
          create: (context) => sl<MosquesCubit>()..loadMosques(),
        ),
      ],
      child: MissionTasksView(missionId: missionId, campaignName: campaignName),
    );
  }
}

class MissionTasksRouteArgs {
  final int missionId;
  final String campaignName;

  const MissionTasksRouteArgs({
    required this.missionId,
    required this.campaignName,
  });
}

class MissionTasksView extends StatefulWidget {
  final int missionId;
  final String campaignName;

  const MissionTasksView({
    super.key,
    required this.missionId,
    required this.campaignName,
  });

  @override
  State<MissionTasksView> createState() => _MissionTasksViewState();
}

class _MissionTasksViewState extends State<MissionTasksView> {
  int _activeSegmentIndex =
      0; // 0: All, 1: Pending, 2: In Progress, 3: Completed

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Text(
          localization.missionTasksTitle,
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(AppIcons.back, color: colors.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: BlocBuilder<MosquesCubit, MosquesState>(
        builder: (context, state) => FloatingActionButton.extended(
          onPressed: () {
            if (state.mosques.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localization.noMosquesForMissionMessage),
                ),
              );
              return;
            }
            _showMissionTaskForm(context, state.mosques);
          },
          icon: const Icon(Icons.add),
          label: Text(localization.addButton),
        ),
      ),
      body: BlocListener<MissionTasksCubit, MissionTasksState>(
        listener: (context, state) {
          if (state is MissionTaskOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localization.localizeMessage(state.message)),
                backgroundColor: colors.primary,
              ),
            );
            context.read<MissionTasksCubit>().fetchMissionTasks(
              widget.missionId,
              limit: null,
            );
          } else if (state is MissionTasksError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localization.localizeMessage(state.message)),
                backgroundColor: colors.error,
              ),
            );
          }
        },
        child: Column(
          children: [
            // Campaign Info Header
            Container(
              width: double.infinity,
              margin: Spacing.mediumPadding,
              padding: Spacing.mediumPadding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.largeBorderRadius,
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localization.currentCampaignLabel,
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Spacing.verticalSpaceTiny,
                  Text(
                    widget.campaignName,
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacing.verticalSpaceSmall,
                  BlocBuilder<MissionTasksCubit, MissionTasksState>(
                    builder: (context, state) {
                      int total = 0;
                      int completed = 0;
                      if (state is MissionTasksLoaded) {
                        total = state.tasks.length;
                        completed = state.tasks
                            .where(
                              (t) =>
                                  t.taskStatus == MissionTaskStatus.completed,
                            )
                            .length;
                      }

                      return Row(
                        children: [
                          Icon(
                            AppIcons.mosque,
                            color: colors.onPrimary,
                            size: 16,
                          ),
                          Spacing.horizontalSpaceSmall,
                          Text(
                            localization.targetMosquesCountLabel(total),
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            localization.completionProgressLabel(
                              completed,
                              total,
                            ),
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // Segmented Filters Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: BlocBuilder<MissionTasksCubit, MissionTasksState>(
                  builder: (context, state) {
                    int total = 0;
                    int pending = 0;
                    int inProgress = 0;
                    int completed = 0;

                    if (state is MissionTasksLoaded) {
                      total = state.tasks.length;
                      pending = state.tasks
                          .where(
                            (t) => t.taskStatus == MissionTaskStatus.pending,
                          )
                          .length;
                      inProgress = state.tasks
                          .where(
                            (t) => t.taskStatus == MissionTaskStatus.inProgress,
                          )
                          .length;
                      completed = state.tasks
                          .where(
                            (t) => t.taskStatus == MissionTaskStatus.completed,
                          )
                          .length;
                    }

                    return Row(
                      children: [
                        _buildFilterChip(
                          localization.allTasksFilterLabel,
                          _activeSegmentIndex == 0,
                          total,
                          0,
                          colors,
                        ),
                        _buildFilterChip(
                          localization.pendingTasksFilterLabel,
                          _activeSegmentIndex == 1,
                          pending,
                          1,
                          colors,
                        ),
                        _buildFilterChip(
                          localization.inProgressTasksFilterLabel,
                          _activeSegmentIndex == 2,
                          inProgress,
                          2,
                          colors,
                        ),
                        _buildFilterChip(
                          localization.completedTasksFilterLabel,
                          _activeSegmentIndex == 3,
                          completed,
                          3,
                          colors,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Spacing.verticalSpaceSmall,

            // Mosque Tasks List
            Expanded(
              child: BlocBuilder<MosquesCubit, MosquesState>(
                builder: (context, mosquesState) {
                  if (mosquesState.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return BlocBuilder<MissionTasksCubit, MissionTasksState>(
                    builder: (context, state) {
                      if (state is MissionTasksLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is MissionTasksError) {
                        return Center(
                          child: Text(
                            localization.localizeMessage(state.message),
                          ),
                        );
                      } else if (state is MissionTasksLoaded) {
                        final allTasks = state.tasks;
                        final filteredTasks = allTasks.where((task) {
                          if (_activeSegmentIndex == 1) {
                            return task.taskStatus == MissionTaskStatus.pending;
                          } else if (_activeSegmentIndex == 2) {
                            return task.taskStatus ==
                                MissionTaskStatus.inProgress;
                          } else if (_activeSegmentIndex == 3) {
                            return task.taskStatus ==
                                MissionTaskStatus.completed;
                          }
                          return true;
                        }).toList();

                        if (filteredTasks.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  AppIcons.mosque,
                                  size: 64,
                                  color: colors.primary.withValues(alpha: 0.2),
                                ),
                                Spacing.verticalSpaceMedium,
                                Text(
                                  localization.noTasksForFilterBody,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        Widget buildTaskCard(MissionTaskEntity task) {
                          final mosque = mosquesState.mosques
                              .cast<MosqueEntity>()
                              .firstWhere(
                                (m) => m.id == task.mosqueId,
                                orElse: () => MosqueEntity(
                                  id: task.mosqueId,
                                  name: localization.fallbackMosqueNameLabel,
                                  district:
                                      localization.fallbackMosqueDistrictLabel,
                                  city: localization.fallbackMosqueCityLabel,
                                  imamName:
                                      localization.fallbackMosqueNameLabel,
                                  imamPhone: '',
                                  createdAt: DateTime.now(),
                                  updatedAt: DateTime.now(),
                                ),
                              );
                          return _buildTaskCard(
                            context,
                            task,
                            mosque,
                            mosquesState.mosques,
                            colors,
                            localization,
                          );
                        }

                        if (_activeSegmentIndex == 0) {
                          return RouteOrderSection(
                            tasks: allTasks,
                            itemBuilder: (_, task) => buildTaskCard(task),
                            onReorder: (orderedTaskIds) {
                              context
                                  .read<MissionTasksCubit>()
                                  .reorderMissionTasks(
                                    widget.missionId,
                                    orderedTaskIds,
                                    successMessage:
                                        localization.savedSuccessfully,
                                  );
                            },
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Spacing.medium,
                          ),
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) =>
                              buildTaskCard(filteredTasks[index]),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String title,
    bool isActive,
    int count,
    int index,
    ColorScheme colors,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeSegmentIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? colors.primary : colors.surface,
          borderRadius: AppRadius.borderRadiusLarge,
          border: Border.all(
            color: isActive ? colors.primary : colors.surfaceContainerHighest,
          ),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive
                    ? colors.onPrimary
                    : colors.onSurface.withValues(alpha: 0.7),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacing.horizontalSpaceTiny,
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isActive
                    ? colors.onPrimary
                    : colors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isActive
                      ? colors.primary
                      : colors.onSurface.withValues(alpha: 0.7),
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

  Widget _buildTaskCard(
    BuildContext context,
    MissionTaskEntity task,
    MosqueEntity mosque,
    List<MosqueEntity> mosques,
    ColorScheme colors,
    AppLocalizations localization,
  ) {
    // Determine status design
    final semanticColors = Theme.of(context).extension<AppSemanticColors>()!;
    Color statusColor = semanticColors.warning;
    String statusText = task.taskStatus.displayName(localization);
    if (task.taskStatus == MissionTaskStatus.completed) {
      statusColor = semanticColors.success;
    } else if (task.taskStatus == MissionTaskStatus.pending) {
      statusColor = semanticColors.info;
    }

    // Determine priority color
    Color priorityColor = colors.error;
    String priorityText = localization.priorityImportant;
    if (task.priority == 'normal') {
      priorityColor = colors.primary;
      priorityText = localization.priorityNormal;
    }

    // Calculate progress
    double progress = 0.0;
    if (task.carpetArea > 0) {
      progress = task.deliveredCarpetArea / task.carpetArea;
    }
    if (progress > 1.0) progress = 1.0;
    final progressPercent = (progress * 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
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
      child: Material(
        color: colors.surface.withValues(alpha: 0),
        borderRadius: AppRadius.mediumBorderRadius,
        child: InkWell(
          onTap: () async {
            await Navigator.of(context).pushNamed<void>(
              AppRouteKeys.taskDetails,
              arguments: TaskDetailsRouteArgs(
                task: task,
                mosqueName: mosque.name,
                mosqueDistrict: mosque.district,
              ),
            );
            if (context.mounted) {
              context.read<MissionTasksCubit>().fetchMissionTasks(
                widget.missionId,
                limit: null,
              );
            }
          },
          borderRadius: AppRadius.mediumBorderRadius,
          child: Padding(
            padding: Spacing.mediumPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        mosque.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: localization.editButton,
                      onPressed: () =>
                          _showMissionTaskForm(context, mosques, task: task),
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: AppRadius.borderRadiusMedium,
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceTiny,
                Row(
                  children: [
                    Icon(AppIcons.location, color: colors.secondary, size: 14),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      mosque.district,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.1),
                        borderRadius: AppRadius.borderRadiusSmall,
                      ),
                      child: Text(
                        '${localization.priorityLabel}: $priorityText',
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceMedium,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${localization.carpetAreaLabel}: '
                      '${task.carpetArea.toInt()} '
                      '${localization.areaSquareMeterUnit}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${localization.completionRateLabel}: $progressPercent%',
                      style: TextStyle(
                        fontSize: 12,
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
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  ),
                ),
                Spacing.verticalSpaceMedium,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${localization.statusLabel}:',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    DropdownButton<String>(
                      value: task.taskStatus.name,
                      icon: const Icon(Icons.arrow_drop_down, size: 18),
                      underline: const SizedBox.shrink(),
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          context.read<MissionTasksCubit>().updateTaskStatus(
                            task.id,
                            newValue,
                            successMessage: localization.savedSuccessfully,
                          );
                        }
                      },
                      items: [
                        ...MissionTaskStatus.values
                            .where(
                              (status) =>
                                  status == task.taskStatus ||
                                  task.taskStatus.canTransitionTo(status),
                            )
                            .map(
                              (status) => DropdownMenuItem(
                                value: status.name,
                                child: Text(status.displayName(localization)),
                              ),
                            ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMissionTaskForm(
    BuildContext context,
    List<MosqueEntity> mosques, {
    MissionTaskEntity? task,
  }) async {
    final missionTask = await Navigator.of(context)
        .pushNamed<MissionTaskEntity>(
          AppRouteKeys.missionTaskForm,
          arguments: MissionTaskFormRouteArgs(
            missionId: widget.missionId,
            mosques: mosques,
            task: task,
          ),
        );
    if (!context.mounted || missionTask == null) return;
    final localization = AppLocalizations.of(context);
    final cubit = context.read<MissionTasksCubit>();
    if (task == null) {
      await cubit.createMissionTask(
        missionTask,
        successMessage: localization.savedSuccessfully,
      );
    } else {
      await cubit.updateMissionTask(
        missionTask,
        successMessage: localization.savedSuccessfully,
      );
    }
  }
}

class MissionTaskFormRouteArgs {
  final int missionId;
  final List<MosqueEntity> mosques;
  final MissionTaskEntity? task;

  const MissionTaskFormRouteArgs({
    required this.missionId,
    required this.mosques,
    this.task,
  });
}

class MissionTaskFormPage extends StatefulWidget {
  final int missionId;
  final List<MosqueEntity> mosques;
  final MissionTaskEntity? task;

  const MissionTaskFormPage({
    super.key,
    required this.missionId,
    required this.mosques,
    this.task,
  });

  @override
  State<MissionTaskFormPage> createState() => _MissionTaskFormPageState();
}

class _MissionTaskFormPageState extends State<MissionTaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _carpetAreaController;
  late final TextEditingController _insulationAreaController;
  late final TextEditingController _glueCountController;
  late int? _selectedMosqueId;
  late String _priority;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _selectedMosqueId =
        task?.mosqueId ??
        (widget.mosques.isEmpty ? null : widget.mosques.first.id);
    _priority = task?.priority ?? 'normal';
    _dueDate = task?.dueDate;
    _carpetAreaController = TextEditingController(
      text: (task?.carpetArea ?? 0).toString(),
    );
    _insulationAreaController = TextEditingController(
      text: (task?.insulationArea ?? 0).toString(),
    );
    _glueCountController = TextEditingController(
      text: (task?.glueCount ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _carpetAreaController.dispose();
    _insulationAreaController.dispose();
    _glueCountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final task = widget.task;
    final now = DateTime.now();
    final missionTask = MissionTaskEntity(
      id: task?.id ?? 0,
      missionId: widget.missionId,
      mosqueId: _selectedMosqueId!,
      priority: _priority,
      carpetArea: double.parse(_carpetAreaController.text.trim()),
      insulationArea: double.parse(_insulationAreaController.text.trim()),
      glueCount: int.parse(_glueCountController.text.trim()),
      deliveredCarpetArea: task?.deliveredCarpetArea ?? 0,
      deliveredInsulationArea: task?.deliveredInsulationArea ?? 0,
      deliveredGlueCount: task?.deliveredGlueCount ?? 0,
      taskNumber: task?.taskNumber ?? 0,
      taskStatus: task?.taskStatus ?? MissionTaskStatus.pending,
      dueDate: _dueDate,
      createdAt: task?.createdAt ?? now,
      updatedAt: now,
      isDeleted: false,
    );

    Navigator.of(context).pop(missionTask);
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final isEditing = widget.task != null;
    return AppFormPage(
      title: isEditing
          ? localization.editMissionTaskTitle
          : localization.addMissionTaskTitle,
      formKey: _formKey,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: _save,
      children: [
        AppFormSection(
          title: localization.missionTasksTitle,
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                initialValue: _selectedMosqueId,
                decoration: InputDecoration(
                  labelText: localization.mosqueNameLabel,
                ),
                items: widget.mosques
                    .map(
                      (mosque) => DropdownMenuItem<int>(
                        value: mosque.id,
                        child: Text(mosque.name),
                      ),
                    )
                    .toList(),
                onChanged: (id) => setState(() => _selectedMosqueId = id),
                validator: (id) => id == null ? localization.noDataFound : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: InputDecoration(
                  labelText: localization.priorityLabel,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'normal',
                    child: Text(localization.priorityNormal),
                  ),
                  DropdownMenuItem(
                    value: 'important',
                    child: Text(localization.priorityImportant),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(localization.taskDueDateLabel),
                subtitle: Text(
                  _dueDate == null
                      ? localization.noTaskDueDate
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(_dueDate!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: localization.selectDateLabel,
                      onPressed: _selectDueDate,
                      icon: const Icon(Icons.calendar_month),
                    ),
                    if (_dueDate != null)
                      IconButton(
                        tooltip: localization.clearDateLabel,
                        onPressed: () => setState(() => _dueDate = null),
                        icon: const Icon(Icons.clear),
                      ),
                  ],
                ),
              ),
              _nonNegativeDoubleField(
                controller: _carpetAreaController,
                label: localization.carpetAreaLabel,
                errorText: localization.invalidNonNegativeNumber,
              ),
              _nonNegativeDoubleField(
                controller: _insulationAreaController,
                label: localization.insulationAreaLabel,
                errorText: localization.invalidNonNegativeNumber,
              ),
              AppNumericFormField(
                controller: _glueCountController,
                allowDecimal: false,
                label: localization.glueCountLabel,
                validator: (value) {
                  final count = int.tryParse(value?.trim() ?? '');
                  return count == null || count < 0
                      ? localization.invalidNonNegativeInteger
                      : null;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  AppNumericFormField _nonNegativeDoubleField({
    required TextEditingController controller,
    required String label,
    required String errorText,
  }) {
    return AppNumericFormField(
      controller: controller,
      label: label,
      validator: (value) {
        final number = double.tryParse(value?.trim() ?? '');
        return number == null || !number.isFinite || number < 0
            ? errorText
            : null;
      },
    );
  }

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime(now.year, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(
        () => _dueDate = DateTime(selected.year, selected.month, selected.day),
      );
    }
  }
}
