import 'package:carpets_tasks/features/execution/presentation/pages/media_gallery_page.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/enums/mosque_task_status.dart';
import '../../../../init_dependencies.dart';
import '../../../human_resources/presentation/cubit/workers_cubit.dart';
import '../../../human_resources/presentation/cubit/workers_state.dart';
import '../../domain/entities/mission_task_entity.dart';
import '../cubit/mission_tasks_cubit.dart';
import '../cubit/mission_tasks_state.dart';
import '../cubit/task_workers_cubit.dart';
import '../cubit/task_workers_state.dart';
import 'assign_workers_page.dart';

class TaskDetailsPage extends StatelessWidget {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const TaskDetailsPage({
    super.key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MissionTasksCubit>(
          create: (context) => sl<MissionTasksCubit>(),
        ),
        BlocProvider<TaskWorkersCubit>(
          create: (context) =>
              sl<TaskWorkersCubit>()..fetchTaskWorkers(task.id),
        ),
        BlocProvider<WorkersCubit>(
          create: (context) => sl<WorkersCubit>()..loadWorkers(),
        ),
      ],
      child: TaskDetailsView(
        task: task,
        mosqueName: mosqueName,
        mosqueDistrict: mosqueDistrict,
      ),
    );
  }
}

class TaskDetailsView extends StatefulWidget {
  final MissionTaskEntity task;
  final String mosqueName;
  final String mosqueDistrict;

  const TaskDetailsView({
    super.key,
    required this.task,
    required this.mosqueName,
    required this.mosqueDistrict,
  });

  @override
  State<TaskDetailsView> createState() => _TaskDetailsViewState();
}

class _TaskDetailsViewState extends State<TaskDetailsView> {
  late MissionTaskEntity _currentTask;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    // Calculate progress percent
    double progress = 0.0;
    if (_currentTask.carpetArea > 0) {
      progress = _currentTask.deliveredCarpetArea / _currentTask.carpetArea;
    }
    if (progress > 1.0) progress = 1.0;
    final progressPercent = (progress * 100).toInt();

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Text(
          localization.taskDetailsTitle,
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
            icon: Icon(AppIcons.location, color: colors.secondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${localization.openInMapsButton}: ${widget.mosqueName}',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<MissionTasksCubit, MissionTasksState>(
            listener: (context, state) {
              if (state is MissionTaskOperationSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.primary,
                  ),
                );
                // In a production app we'd fetch details to get updated model,
                // but since we are handling local DB state, let's keep it responsive.
              } else if (state is MissionTasksError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.error,
                  ),
                );
              }
            },
          ),
          BlocListener<TaskWorkersCubit, TaskWorkersState>(
            listener: (context, state) {
              if (state is TaskWorkerOperationSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.primary,
                  ),
                );
                context.read<TaskWorkersCubit>().fetchTaskWorkers(
                  _currentTask.id,
                );
              } else if (state is TaskWorkersError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.error,
                  ),
                );
              }
            },
          ),
        ],
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Execution Progress Header Card
              Container(
                margin: Spacing.mediumPadding,
                padding: Spacing.mediumPadding,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.largeBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.02),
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
                        Text(
                          localization.taskExecutionProgressTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          '$progressPercent%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: progressPercent == 100
                                ? colors.primary
                                : colors.secondary,
                          ),
                        ),
                      ],
                    ),
                    Spacing.verticalSpaceSmall,
                    ClipRRect(
                      borderRadius: AppRadius.borderRadiusMedium,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: colors.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progressPercent == 100
                              ? colors.primary
                              : colors.secondary,
                        ),
                      ),
                    ),
                    Spacing.verticalSpaceMedium,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildIndicatorStats(
                          colors,
                          'المساحة المنجزة',
                          '${_currentTask.deliveredCarpetArea.toInt()} / ${_currentTask.carpetArea.toInt()} م²',
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: colors.surfaceContainerHighest,
                        ),
                        _buildIndicatorStats(
                          colors,
                          'اللباد المركب',
                          '${_currentTask.deliveredInsulationArea.toInt()} / ${_currentTask.insulationArea.toInt()} م²',
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: colors.surfaceContainerHighest,
                        ),
                        _buildIndicatorStats(
                          colors,
                          'علب الصمغ',
                          '${_currentTask.deliveredGlueCount} / ${_currentTask.glueCount} علبة',
                        ),
                      ],
                    ),
                    Spacing.verticalSpaceSmall,
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _showUpdateQuantitiesDialog(context),
                        icon: const Icon(AppIcons.edit, size: 16),
                        label: const Text(
                          'تحديث الكميات المنجزة',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Required Materials Details Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: Spacing.medium),
                padding: Spacing.mediumPadding,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.largeBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.requiredMaterialsSectionTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Spacing.verticalSpaceMedium,
                    _buildMaterialRow(
                      colors,
                      AppIcons.mosque,
                      'سجاد بلجيكي عالي الجودة',
                      '${_currentTask.carpetArea.toInt()} م²',
                      'تم التسليم ${_currentTask.deliveredCarpetArea.toInt()} م²',
                    ),
                    Divider(height: 24, color: colors.surfaceContainerHighest),
                    _buildMaterialRow(
                      colors,
                      AppIcons.materials,
                      'لباد وطني عازل (10 ملم)',
                      '${_currentTask.insulationArea.toInt()} م²',
                      'تم التسليم ${_currentTask.deliveredInsulationArea.toInt()} م²',
                    ),
                    Divider(height: 24, color: colors.surfaceContainerHighest),
                    _buildMaterialRow(
                      colors,
                      AppIcons.inventory,
                      'صمغ تركي مخصص للمساجد',
                      '${_currentTask.glueCount} علب جامبو',
                      'تم التسليم ${_currentTask.deliveredGlueCount} علب',
                    ),
                  ],
                ),
              ),

              // Work Team Card
              Container(
                margin: Spacing.mediumPadding,
                padding: Spacing.mediumPadding,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.largeBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.02),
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
                        Text(
                          localization.workTeamSectionTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AssignWorkersPage(
                                  task: _currentTask,
                                  mosqueName: widget.mosqueName,
                                  mosqueDistrict: widget.mosqueDistrict,
                                ),
                              ),
                            );
                            if (result == true && context.mounted) {
                              context.read<TaskWorkersCubit>().fetchTaskWorkers(
                                _currentTask.id,
                              );
                            }
                          },
                          icon: const Icon(AppIcons.add, size: 16),
                          label: Text(
                            localization.addWorkerButton,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Spacing.verticalSpaceSmall,
                    BlocBuilder<TaskWorkersCubit, TaskWorkersState>(
                      builder: (context, state) {
                        if (state is TaskWorkersLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is TaskWorkersError) {
                          return Text(state.message);
                        } else if (state is TaskWorkersLoaded) {
                          final assignments = state.workers;
                          if (assignments.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: Spacing.medium,
                              ),
                              child: Center(
                                child: Text(
                                  'لم يتم تعيين عمال بعد لهذه المهمة.',
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          }

                          return BlocBuilder<WorkersCubit, WorkersState>(
                            builder: (context, workersState) {
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: assignments.length,
                                itemBuilder: (context, index) {
                                  final assignment = assignments[index];
                                  final worker = workersState.workers
                                      .firstWhere(
                                        (w) => w.id == assignment.workerId,
                                        orElse: () => WorkerEntity(
                                          id: assignment.workerId,
                                          name: 'مفرش ميداني',
                                          phone: '',
                                        ),
                                      );

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: Spacing.small,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor:
                                              colors.surfaceContainerHighest,
                                          child: Icon(
                                            AppIcons.person,
                                            color: colors.onSurfaceVariant,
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
                                                ),
                                              ),
                                              Text(
                                                'الحصة: ${assignment.assignedArea.toInt()} م²',
                                                style: TextStyle(
                                                    color:
                                                      colors.onSurfaceVariant,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            AppIcons.call,
                                            color: colors.primary,
                                          ),
                                          onPressed: () {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${localization.quickCallButton}: ${worker.phone}',
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            AppIcons.delete,
                                            color: colors.error,
                                          ),
                                          onPressed: () {
                                            context
                                                .read<TaskWorkersCubit>()
                                                .removeWorker(assignment.id);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.medium,
                  vertical: Spacing.small,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MediaGalleryPage(
                                mosqueId: _currentTask.mosqueId,
                                mosqueName: widget.mosqueName,
                                missionTaskId: _currentTask.id,
                                taskNumber: _currentTask.taskNumber,
                              ),
                            ),
                          );
                        },
                        icon: Icon(AppIcons.camera, color: colors.primary),
                        label: Text(
                          localization.uploadExecutionPhotoButton,
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.mediumBorderRadius,
                          ),
                        ),
                      ),
                    ),
                    Spacing.horizontalSpaceMedium,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final cubit = context.read<MissionTasksCubit>();
                          final quantitiesSaved = await cubit
                              .updateTaskDeliveredQuantities(
                                _currentTask.id,
                                _currentTask.carpetArea,
                                _currentTask.insulationArea,
                                _currentTask.glueCount,
                                successMessage: localization.savedSuccessfully,
                              );
                          if (!quantitiesSaved || !mounted) return;

                          final statusSaved = await cubit.updateTaskStatus(
                            _currentTask.id,
                            MissionTaskStatus.completed.name,
                            successMessage: localization.savedSuccessfully,
                          );
                          if (!statusSaved || !mounted) return;

                          setState(() {
                            _currentTask = _currentTask.copyWith(
                              deliveredCarpetArea: _currentTask.carpetArea,
                              deliveredInsulationArea:
                                  _currentTask.insulationArea,
                              deliveredGlueCount: _currentTask.glueCount,
                              taskStatus: MissionTaskStatus.completed,
                              updatedAt: DateTime.now(),
                            );
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.mediumBorderRadius,
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          localization.completeTaskButton,
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Spacing.verticalSpaceLarge,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicatorStats(ColorScheme colors, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
        ),
        Spacing.verticalSpaceTiny,
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialRow(
    ColorScheme colors,
    IconData icon,
    String title,
    String requiredText,
    String deliveredText,
  ) {
    return Row(
      children: [
        Container(
          padding: Spacing.smallPadding,
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(alpha: 0.2),
            borderRadius: AppRadius.smallBorderRadius,
          ),
          child: Icon(icon, color: colors.primary),
        ),
        Spacing.horizontalSpaceMedium,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                  fontSize: 14,
                ),
              ),
              Spacing.verticalSpaceTiny,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    requiredText,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    deliveredText,
                    style: TextStyle(
                      color: colors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showUpdateQuantitiesDialog(BuildContext context) {
    final cubit = context.read<MissionTasksCubit>();
    final localization = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => DeliveredQuantitiesDialog(
        task: _currentTask,
        onSave: (carpet, insulation, glue) async {
          final saved = await cubit.updateTaskDeliveredQuantities(
            _currentTask.id,
            carpet,
            insulation,
            glue,
            successMessage: localization.savedSuccessfully,
          );
          if (saved && mounted) {
            setState(() {
              _currentTask = _currentTask.copyWith(
                deliveredCarpetArea: carpet,
                deliveredInsulationArea: insulation,
                deliveredGlueCount: glue,
                updatedAt: DateTime.now(),
              );
            });
          }
          return saved;
        },
      ),
    );
  }
}

class DeliveredQuantitiesDialog extends StatefulWidget {
  final MissionTaskEntity task;
  final Future<bool> Function(double carpet, double insulation, int glue)
  onSave;

  const DeliveredQuantitiesDialog({
    super.key,
    required this.task,
    required this.onSave,
  });

  @override
  State<DeliveredQuantitiesDialog> createState() =>
      _DeliveredQuantitiesDialogState();
}

class _DeliveredQuantitiesDialogState extends State<DeliveredQuantitiesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _carpetController;
  late final TextEditingController _insulationController;
  late final TextEditingController _glueController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _carpetController = TextEditingController(
      text: widget.task.deliveredCarpetArea.toString(),
    );
    _insulationController = TextEditingController(
      text: widget.task.deliveredInsulationArea.toString(),
    );
    _glueController = TextEditingController(
      text: widget.task.deliveredGlueCount.toString(),
    );
  }

  @override
  void dispose() {
    _carpetController.dispose();
    _insulationController.dispose();
    _glueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await widget.onSave(
      double.parse(_carpetController.text.trim()),
      double.parse(_insulationController.text.trim()),
      int.parse(_glueController.text.trim()),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(localization.updateDeliveredQuantitiesTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _nonNegativeDoubleField(
                controller: _carpetController,
                label: localization.deliveredCarpetLabel,
                errorText: localization.invalidNonNegativeNumber,
              ),
              _nonNegativeDoubleField(
                controller: _insulationController,
                label: localization.deliveredInsulationLabel,
                errorText: localization.invalidNonNegativeNumber,
              ),
              TextFormField(
                controller: _glueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: localization.deliveredGlueLabel,
                ),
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
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(localization.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(localization.confirm),
        ),
      ],
    );
  }

  TextFormField _nonNegativeDoubleField({
    required TextEditingController controller,
    required String label,
    required String errorText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final number = double.tryParse(value?.trim() ?? '');
        return number == null || !number.isFinite || number < 0
            ? errorText
            : null;
      },
    );
  }
}
