import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/core/widgets/app_form_page.dart'
    show AppFormPage, AppFormSection, AppNumericFormField;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/localization/app_localization_messages.dart';
import '../../../../init_dependencies.dart';
import '../../../human_resources/domain/entities/worker_entity.dart';
import '../../../human_resources/presentation/cubit/workers_cubit.dart';
import '../../../human_resources/presentation/cubit/workers_state.dart';
import '../../domain/entities/mission_task_entity.dart';
import '../../domain/entities/mission_task_worker_entity.dart';
import '../cubit/task_workers_cubit.dart';
import '../cubit/task_workers_state.dart';

class AssignWorkersPage extends StatelessWidget {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const AssignWorkersPage({
    super.key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WorkersCubit>(
          create: (context) => sl<WorkersCubit>()..loadWorkers(),
        ),
        BlocProvider<TaskWorkersCubit>(
          create: (context) =>
              sl<TaskWorkersCubit>()..fetchTaskWorkers(task.id),
        ),
      ],
      child: AssignWorkersView(
        task: task,
        mosqueName: mosqueName,
        mosqueDistrict: mosqueDistrict,
      ),
    );
  }
}

class AssignWorkersRouteArgs {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const AssignWorkersRouteArgs({
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  });
}

class AssignWorkersView extends StatefulWidget {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const AssignWorkersView({
    super.key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  });

  @override
  State<AssignWorkersView> createState() => _AssignWorkersViewState();
}

class _AssignWorkersViewState extends State<AssignWorkersView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Text(
          localization.assignWorkersPageTitle,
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
      body: BlocListener<TaskWorkersCubit, TaskWorkersState>(
        listener: (context, state) {
          if (state is TaskWorkerOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localization.localizeMessage(state.message)),
                backgroundColor: colors.primary,
              ),
            );
            context.read<TaskWorkersCubit>().fetchTaskWorkers(widget.task.id);
          } else if (state is TaskWorkersError) {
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
            // Mosque Header Info Card
            Container(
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
                    color: colors.primary.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.mosqueName,
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.small,
                          vertical: Spacing.xsmall,
                        ),
                        decoration: BoxDecoration(
                          color: colors.onPrimary.withValues(alpha: 0.24),
                          borderRadius: AppRadius.borderRadiusFull,
                        ),
                        child: Text(
                          widget.task.priority,
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Spacing.verticalSpaceSmall,
                  Row(
                    children: [
                      Icon(
                        AppIcons.location,
                        color: colors.onPrimary,
                        size: AppSizes.iconSmall,
                      ),
                      Spacing.horizontalSpaceSmall,
                      Expanded(
                        child: Text(
                          '${localization.mosqueAreaLabel}: ${widget.mosqueDistrict}',
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Spacing.verticalSpaceMedium,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localization.assignedAreaRequiredLabel,
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 12,
                            ),
                          ),
                          Spacing.verticalSpaceTiny,
                          Text(
                            localization.assignedAreaValueLabel(
                              widget.task.carpetArea.toString(),
                            ),
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localization.expectedDeliveryDateLabel,
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 12,
                            ),
                          ),
                          Spacing.verticalSpaceTiny,
                          Text(
                            widget.task.createdAt.toLocal().toString().split(
                              ' ',
                            )[0],
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar & Filter Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: localization.workerSearchHint,
                  prefixIcon: const Icon(AppIcons.search),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: Spacing.smallPadding,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.mediumBorderRadius,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Available Workers Section Title
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.medium,
                Spacing.small,
                Spacing.medium,
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BlocBuilder<WorkersCubit, WorkersState>(
                    builder: (context, state) {
                      final count = state.workers.length;
                      return Text(
                        localization.availableWorkersTitle(count),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Workers List
            Expanded(
              child: BlocBuilder<WorkersCubit, WorkersState>(
                builder: (context, workersState) {
                  if (workersState.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (workersState.isError) {
                    return Center(child: Text(workersState.errorMessage ?? ''));
                  }

                  final filteredWorkers = workersState.workers.where((worker) {
                    final query = _searchQuery.toLowerCase();
                    return worker.name.toLowerCase().contains(query) ||
                        worker.phone.toLowerCase().contains(query);
                  }).toList();

                  if (filteredWorkers.isEmpty) {
                    return Center(
                      child: Icon(
                        AppIcons.workers,
                        size: 64,
                        color: colors.onSurfaceVariant,
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredWorkers.length,
                    padding: Spacing.mediumPadding,
                    itemBuilder: (context, index) {
                      final worker = filteredWorkers[index];
                      return BlocBuilder<TaskWorkersCubit, TaskWorkersState>(
                        builder: (context, assignmentsState) {
                          MissionTaskWorkerEntity? assignment;
                          if (assignmentsState is TaskWorkersLoaded) {
                            for (final item in assignmentsState.workers) {
                              if (item.workerId == worker.id) {
                                assignment = item;
                                break;
                              }
                            }
                          }

                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: Spacing.small,
                            ),
                            padding: Spacing.smallPadding,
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
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: AppSizes.avatarMedium / 2,
                                  backgroundColor: colors.primaryContainer,
                                  child: Text(
                                    worker.name.isNotEmpty
                                        ? worker.name[0]
                                        : 'W',
                                    style: TextStyle(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Spacing.horizontalSpaceMedium,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        worker.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: colors.onSurface,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Spacing.verticalSpaceTiny,
                                      Row(
                                        children: [
                                          Icon(
                                            AppIcons.call,
                                            color: colors.onSurfaceVariant,
                                            size: 14,
                                          ),
                                          Spacing.horizontalSpaceSmall,
                                          Text(
                                            worker.phone,
                                            style: TextStyle(
                                              color: colors.onSurfaceVariant,
                                              fontSize: 12,
                                            ),
                                            textDirection: TextDirection.ltr,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (assignment == null)
                                  ElevatedButton(
                                    onPressed: () =>
                                        _showAssignmentForm(worker),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colors.secondary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            AppRadius.smallBorderRadius,
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: Spacing.medium,
                                      ),
                                    ),
                                    child: Text(
                                      localization.allocateButton,
                                      style: TextStyle(
                                        color: colors.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: localization.editButton,
                                        onPressed: () => _showAssignmentForm(
                                          worker,
                                          assignment: assignment,
                                        ),
                                        icon: const Icon(AppIcons.edit),
                                        color: colors.primary,
                                      ),
                                      IconButton(
                                        tooltip:
                                            localization.removeAssignmentLabel,
                                        onPressed: () => _confirmRemove(
                                          context,
                                          worker,
                                          assignment!,
                                        ),
                                        icon: const Icon(AppIcons.delete),
                                        color: colors.error,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            // Assignment Summary Footer Card
            BlocBuilder<TaskWorkersCubit, TaskWorkersState>(
              builder: (context, state) {
                List<MissionTaskWorkerEntity> assigned = [];
                if (state is TaskWorkersLoaded) {
                  assigned = state.workers;
                }

                final totalArea = assigned.fold<double>(
                  0,
                  (sum, w) => sum + w.assignedArea,
                );

                return Container(
                  padding: Spacing.mediumPadding,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: AppRadius.radiusXl,
                      topRight: AppRadius.radiusXl,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              localization.selectedWorkersCountLabel,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              localization.workerCountValueLabel(
                                assigned.length,
                              ),
                              style: TextStyle(
                                color: colors.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Spacing.verticalSpaceSmall,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              localization.totalAllocatedCapacityLabel,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              localization.assignedAreaValueLabel(
                                totalArea.toString(),
                              ),
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Spacing.verticalSpaceMedium,
                        SizedBox(
                          width: AppSizes.buttonWidth,
                          height: AppSizes.smallButtonHeight + 8,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.mediumBorderRadius,
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              localization.confirmAllocationButton,
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAssignmentForm(
    WorkerEntity worker, {
    MissionTaskWorkerEntity? assignment,
  }) async {
    final result = await Navigator.of(context)
        .pushNamed<MissionTaskWorkerEntity>(
          AppRouteKeys.workerAssignmentForm,
          arguments: WorkerAssignmentFormRouteArgs(
            task: widget.task,
            worker: worker,
            assignment: assignment,
          ),
        );
    if (!mounted || result == null) return;
    final cubit = context.read<TaskWorkersCubit>();
    if (assignment == null) {
      await cubit.assignWorker(result);
    } else {
      await cubit.updateAssignment(result);
    }
  }

  void _confirmRemove(
    BuildContext context,
    WorkerEntity worker,
    MissionTaskWorkerEntity assignment,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).removeAssignmentLabel),
        content: Text(
          AppLocalizations.of(
            context,
          ).removeAssignmentConfirmation(worker.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context).cancelButton),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskWorkersCubit>().removeWorker(assignment.id);
              Navigator.of(dialogContext).pop();
            },
            child: Text(
              AppLocalizations.of(context).removeAssignmentLabel,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerAssignmentFormRouteArgs {
  final MissionTaskEntity task;
  final WorkerEntity worker;
  final MissionTaskWorkerEntity? assignment;

  const WorkerAssignmentFormRouteArgs({
    required this.task,
    required this.worker,
    this.assignment,
  });
}

class WorkerAssignmentFormPage extends StatefulWidget {
  final MissionTaskEntity task;
  final WorkerEntity worker;
  final MissionTaskWorkerEntity? assignment;

  const WorkerAssignmentFormPage({
    super.key,
    required this.task,
    required this.worker,
    this.assignment,
  });

  @override
  State<WorkerAssignmentFormPage> createState() =>
      _WorkerAssignmentFormPageState();
}

class _WorkerAssignmentFormPageState extends State<WorkerAssignmentFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _areaController;
  late final TextEditingController _earnedController;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(
      text:
          widget.assignment?.assignedArea.toString() ??
          widget.task.carpetArea.toString(),
    );
    _earnedController = TextEditingController(
      text:
          widget.assignment?.earnedAmount.toString() ??
          (widget.task.carpetArea * 10).toString(),
    );
  }

  @override
  void dispose() {
    _areaController.dispose();
    _earnedController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final assignment = widget.assignment;
    Navigator.of(context).pop(
      MissionTaskWorkerEntity(
        id: assignment?.id ?? 0,
        missionTaskId: widget.task.id,
        workerId: widget.worker.id!,
        assignedArea: double.parse(_areaController.text.trim()),
        earnedAmount: double.parse(_earnedController.text.trim()),
        createdAt: assignment?.createdAt ?? now,
        updatedAt: now,
        isDeleted: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final isEditing = widget.assignment != null;
    return AppFormPage(
      title: isEditing
          ? localization.editWorkerAssignmentTitle(widget.worker.name)
          : localization.allocateWorkerTitle(widget.worker.name),
      formKey: _formKey,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: _save,
      children: [
        AppFormSection(
          title: localization.workerAssignmentSection,
          child: Column(
            children: [
              AppNumericFormField(
                controller: _areaController,
                label: localization.assignedAreaRequiredLabel,
                suffixText: localization.areaSquareMeterUnit,
                validator: (value) {
                  final area = double.tryParse(value?.trim() ?? '');
                  return area == null || !area.isFinite || area <= 0
                      ? localization.assignmentAreaInvalid
                      : null;
                },
              ),
              const SizedBox(height: 16),
              AppNumericFormField(
                controller: _earnedController,
                label: localization.expectedEarningsLabel,
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  return amount == null || !amount.isFinite || amount < 0
                      ? localization.assignmentEarningsInvalid
                      : null;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
