import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddWorkerPage extends StatefulWidget {
  const AddWorkerPage({super.key, this.worker});

  final WorkerEntity? worker;

  @override
  State<AddWorkerPage> createState() => _AddWorkerPageState();
}

class _AddWorkerPageState extends State<AddWorkerPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.worker?.name ?? '');
    _phoneController = TextEditingController(text: widget.worker?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final worker = WorkerEntity(
      id: widget.worker?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      createdAt: widget.worker?.createdAt ?? now,
      updatedAt: now,
      isDeleted: widget.worker?.isDeleted ?? false,
    );
    final cubit = context.read<WorkersCubit>();
    if (widget.worker == null) {
      cubit.addWorker(worker);
    } else {
      cubit.updateWorker(worker);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<WorkersCubit, WorkersState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == WorkersStatus.addSuccess ||
              current.status == WorkersStatus.updateSuccess ||
              current.status == WorkersStatus.failure),
      listener: (context, state) {
        if (state.isError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? ''),
              backgroundColor: colors.error,
            ),
          );
        } else {
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.worker == null
                  ? localization.addWorkerTitle
                  : localization.editWorkerTitle,
              style: AppTextTheme.titleLarge,
            ),
            centerTitle: true,
            leading: IconButton(
              tooltip: localization.cancelButton,
              icon: Icon(AppIcons.back, color: colors.onSurfaceVariant),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              children: [
                Form(
                  key: _formKey,
                  child: ListView(
                    padding: Spacing.mediumPadding,
                    children: [
                      TextFormField(
                        key: const Key('worker-name'),
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: localization.fullNameLabel,
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? localization.fullNameLabel
                                : null,
                      ),
                      Spacing.verticalSpaceMedium,
                      TextFormField(
                        key: const Key('worker-phone'),
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: localization.phoneLabel,
                        ),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? localization.phoneLabel
                                : null,
                      ),
                      Spacing.verticalSpaceLarge,
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(localization.cancelButton),
                            ),
                          ),
                          Spacing.horizontalSpaceMedium,
                          Expanded(
                            child: ElevatedButton(
                              onPressed: state.isLoading ? null : _submit,
                              child: Text(localization.saveButton),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (state.isLoading)
                  ColoredBox(
                    color: colors.scrim.withValues(alpha: 0.26),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
