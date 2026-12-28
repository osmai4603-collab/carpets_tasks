import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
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
    Key? key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  }) : super(key: key);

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

class AssignWorkersView extends StatefulWidget {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const AssignWorkersView({
    Key? key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  }) : super(key: key);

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
    final localization = AppLocalizations.of(context)!;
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
          icon: const Icon(AppIcons.back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocListener<TaskWorkersCubit, TaskWorkersState>(
        listener: (context, state) {
          if (state is TaskWorkerOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.primary,
              ),
            );
            context.read<TaskWorkersCubit>().fetchTaskWorkers(widget.task.id);
          } else if (state is TaskWorkersError) {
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
                          style: const TextStyle(
                            color: Colors.white,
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
                          color: Colors.white24,
                          borderRadius: AppRadius.borderRadiusFull,
                        ),
                        child: Text(
                          widget.task.priority,
                          style: const TextStyle(
                            color: Colors.white,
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
                      const Icon(
                        AppIcons.location,
                        color: Colors.white70,
                        size: AppSizes.iconSmall,
                      ),
                      Spacing.horizontalSpaceSmall,
                      Expanded(
                        child: Text(
                          '${localization.mosqueAreaLabel}: ${widget.mosqueDistrict}',
                          style: const TextStyle(
                            color: Colors.white70,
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
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Spacing.verticalSpaceTiny,
                          Text(
                            '${widget.task.carpetArea} م²',
                            style: const TextStyle(
                              color: Colors.white,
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
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Spacing.verticalSpaceTiny,
                          Text(
                            widget.task.createdAt.toLocal().toString().split(
                              ' ',
                            )[0],
                            style: const TextStyle(
                              color: Colors.white,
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
                    return const Center(
                      child: Icon(
                        AppIcons.workers,
                        size: 64,
                        color: Colors.grey,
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
                                  color: Colors.black.withValues(alpha: 0.02),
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
                                          const Icon(
                                            AppIcons.call,
                                            color: Colors.grey,
                                            size: 14,
                                          ),
                                          Spacing.horizontalSpaceSmall,
                                          Text(
                                            worker.phone,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (assignment == null)
                                  ElevatedButton(
                                    onPressed: () =>
                                        _showAssignDialog(context, worker),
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
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'تعديل التعيين',
                                        onPressed: () => _showEditDialog(
                                          context,
                                          worker,
                                          assignment!,
                                        ),
                                        icon: const Icon(AppIcons.edit),
                                        color: colors.primary,
                                      ),
                                      IconButton(
                                        tooltip: 'إزالة التعيين',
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
                        color: Colors.black.withValues(alpha: 0.05),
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
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${assigned.length} عمال',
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
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '$totalArea م²',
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
                              style: const TextStyle(
                                color: Colors.white,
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

  void _showEditDialog(
    BuildContext context,
    WorkerEntity worker,
    MissionTaskWorkerEntity assignment,
  ) {
    final colors = Theme.of(context).colorScheme;
    final areaController = TextEditingController(
      text: assignment.assignedArea.toString(),
    );
    final earnedController = TextEditingController(
      text: assignment.earnedAmount.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('تعديل تعيين ${worker.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: areaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'المساحة المخصصة',
                suffixText: 'م²',
              ),
            ),
            Spacing.verticalSpaceSmall,
            TextField(
              controller: earnedController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'الأجر المتوقع',
                suffixText: 'ر.س',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final area = double.tryParse(areaController.text);
              final earned = double.tryParse(earnedController.text);
              if (area == null || area <= 0 || earned == null || earned < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('يجب إدخال مساحة وأجر غير سالبين'),
                    backgroundColor: colors.error,
                  ),
                );
                return;
              }
              context.read<TaskWorkersCubit>().updateAssignment(
                MissionTaskWorkerEntity(
                  id: assignment.id,
                  missionTaskId: assignment.missionTaskId,
                  workerId: assignment.workerId,
                  assignedArea: area,
                  earnedAmount: earned,
                  createdAt: assignment.createdAt,
                  updatedAt: DateTime.now(),
                  isDeleted: false,
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(
    BuildContext context,
    WorkerEntity worker,
    MissionTaskWorkerEntity assignment,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إزالة التعيين'),
        content: Text('هل تريد إزالة ${worker.name} من هذه المهمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskWorkersCubit>().removeWorker(assignment.id);
              Navigator.of(dialogContext).pop();
            },
            child: Text(
              'إزالة',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignDialog(BuildContext context, WorkerEntity worker) {
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final areaController = TextEditingController(
      text: widget.task.carpetArea.toString(),
    );
    final earnedController = TextEditingController(
      text: (widget.task.carpetArea * 10).toString(),
    );

    showDialog(
      context: context,
      builder: (dialContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorderRadius,
          ),
          title: Text(
            '${localization.allocateButton}: ${worker.name}',
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: areaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: localization.assignedAreaRequiredLabel,
                  suffixText: 'م²',
                ),
                onChanged: (val) {
                  final parsed = double.tryParse(val) ?? 0;
                  earnedController.text = (parsed * 10).toString();
                },
              ),
              Spacing.verticalSpaceSmall,
              TextField(
                controller: earnedController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'الأجر المتوقع (ريال)',
                  suffixText: 'ر.س',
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
                final area = double.tryParse(areaController.text);
                final earned = double.tryParse(earnedController.text);

                if (area == null || area <= 0 || earned == null || earned < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'يجب أن تكون المساحة أكبر من صفر والأجر غير سالب',
                      ),
                      backgroundColor: colors.error,
                    ),
                  );
                  return;
                }
                context.read<TaskWorkersCubit>().assignWorker(
                  MissionTaskWorkerEntity(
                    id: 0,
                    missionTaskId: widget.task.id,
                    workerId: worker.id!,
                    assignedArea: area,
                    earnedAmount: earned,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    isDeleted: false,
                  ),
                );
                Navigator.of(dialContext).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: colors.primary),
              child: Text(
                localization.confirm,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
