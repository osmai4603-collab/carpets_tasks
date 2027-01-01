import 'package:carpets_tasks/core/widgets/app_form_page.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/donor_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class DonorFormPage extends StatefulWidget {
  final DonorEntity? donor;

  const DonorFormPage({super.key, this.donor});

  @override
  State<DonorFormPage> createState() => _DonorFormPageState();
}

class _DonorFormPageState extends State<DonorFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.donor?.name ?? '');
    _phoneController = TextEditingController(text: widget.donor?.phone ?? '');
    _notesController = TextEditingController(text: widget.donor?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save(AppLocalizations localization) {
    if (!_formKey.currentState!.validate()) return;
    final donor = widget.donor;
    final now = DateTime.now().toIso8601String();
    Navigator.of(context).pop(
      DonorEntity(
        id: donor?.id ?? 0,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: donor?.createdAt ?? now,
        updatedAt: now,
        isDeleted: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AppFormPage(
      title: widget.donor == null
          ? localization.donorAddAction
          : localization.donorEditAction,
      formKey: _formKey,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: () => _save(localization),
      children: [
        AppFormSection(
          title: localization.donorRecordsTab,
          child: Column(
            children: [
              TextFormField(
                key: const ValueKey('donor-name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: localization.nameLabel),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.donorRequiredField
                    : null,
              ),
              const SizedBox(height: 16),
              AppPhoneFormField(
                key: const ValueKey('donor-phone-field'),
                controller: _phoneController,
                label: localization.phoneLabel,
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.donorRequiredField
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('donor-notes-field'),
                controller: _notesController,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(labelText: localization.notesLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
