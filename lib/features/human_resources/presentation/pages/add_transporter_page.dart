import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddTransporterPage extends StatefulWidget {
  const AddTransporterPage({super.key, this.transporter});

  final TransporterEntity? transporter;

  @override
  State<AddTransporterPage> createState() => _AddTransporterPageState();
}

class _AddTransporterPageState extends State<AddTransporterPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _routesController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;
  late TransporterTypeEnum _selectedType;

  @override
  void initState() {
    super.initState();
    final transporter = widget.transporter;
    _nameController = TextEditingController(text: transporter?.name ?? '');
    _phoneController = TextEditingController(text: transporter?.phone ?? '');
    _routesController = TextEditingController(text: transporter?.routes ?? '');
    _addressController = TextEditingController(text: transporter?.address ?? '');
    _notesController = TextEditingController(text: transporter?.notes ?? '');
    _selectedType = transporter?.type ?? TransporterTypeEnum.pickup;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _routesController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final transporter = TransporterEntity(
      id: widget.transporter?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      type: _selectedType,
      routes: _routesController.text.trim().isEmpty
          ? null
          : _routesController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: widget.transporter?.createdAt ?? now,
      updatedAt: now,
      isDeleted: widget.transporter?.isDeleted ?? false,
    );
    final cubit = context.read<TransportersCubit>();
    if (widget.transporter == null) {
      cubit.addTransporter(transporter);
    } else {
      cubit.updateTransporter(transporter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<TransportersCubit, TransportersState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == TransportersStatus.addSuccess ||
              current.status == TransportersStatus.updateSuccess ||
              current.status == TransportersStatus.failure),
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
              widget.transporter == null
                  ? localization.addTransporterTitle
                  : localization.editTransporterTitle,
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
                        key: const Key('transporter-name'),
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
                        key: const Key('transporter-phone'),
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: localization.phoneLabel,
                        ),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? localization.phoneLabel
                                : null,
                      ),
                      Spacing.verticalSpaceMedium,
                      DropdownButtonFormField<TransporterTypeEnum>(
                        initialValue: _selectedType,
                        decoration: InputDecoration(
                          labelText: localization.transporterTypeLabel,
                        ),
                        items: TransporterTypeEnum.values
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.displayName(localization)),
                              ),
                            )
                            .toList(),
                        onChanged: (type) {
                          if (type != null) {
                            setState(() => _selectedType = type);
                          }
                        },
                      ),
                      Spacing.verticalSpaceMedium,
                      TextFormField(
                        key: const Key('transporter-routes'),
                        controller: _routesController,
                        decoration: InputDecoration(
                          labelText: localization.mosquesTitle,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      Spacing.verticalSpaceMedium,
                      TextFormField(
                        key: const Key('transporter-address'),
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: localization.addressLabel,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      Spacing.verticalSpaceMedium,
                      TextFormField(
                        key: const Key('transporter-notes'),
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText: localization.notesLabel,
                        ),
                        maxLines: 3,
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
