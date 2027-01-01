import 'package:carpets_tasks/core/widgets/app_form_page.dart'
    show AppFormPage, AppFormSection, AppPhoneFormField;
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class MosqueFormSubmission {
  final MosqueEntity mosque;
  final List<MosquePersonnelEntity> personnel;

  const MosqueFormSubmission({required this.mosque, required this.personnel});
}

class MosqueFormPage extends StatefulWidget {
  final MosqueEntity? mosque;
  final Future<List<MosquePersonnelEntity>> Function(int mosqueId)
  loadPersonnel;

  const MosqueFormPage({super.key, this.mosque, required this.loadPersonnel});

  @override
  State<MosqueFormPage> createState() => _MosqueFormPageState();
}

class _MosqueFormPageState extends State<MosqueFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _districtController;
  List<_PersonnelEditor>? _personnel;
  bool _loadingPersonnel = false;
  Object? _personnelError;

  @override
  void initState() {
    super.initState();
    final mosque = widget.mosque;
    _nameController = TextEditingController(text: mosque?.name ?? '');
    _cityController = TextEditingController(text: mosque?.city ?? '');
    _districtController = TextEditingController(text: mosque?.district ?? '');
    _loadPersonnel();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    for (final person in _personnel ?? const <_PersonnelEditor>[]) {
      person.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPersonnel() async {
    final mosqueId = widget.mosque?.id;
    if (mosqueId == null) {
      _personnel = [_PersonnelEditor(role: MosquePersonnelRole.imam)];
      return;
    }
    setState(() {
      _loadingPersonnel = true;
      _personnelError = null;
      _personnel = null;
    });
    try {
      final personnel = await widget.loadPersonnel(mosqueId);
      if (!mounted) return;
      setState(() {
        _personnel = personnel.map(_PersonnelEditor.fromEntity).toList();
        _loadingPersonnel = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _personnelError = error;
        _loadingPersonnel = false;
      });
    }
  }

  void _addPersonnel(MosquePersonnelRole role) {
    setState(() {
      (_personnel ??= []).add(_PersonnelEditor(role: role));
    });
  }

  void _removePersonnel(_PersonnelEditor person) {
    setState(() => _personnel!.remove(person));
    person.dispose();
  }

  void _save() {
    final personnel = _personnel;
    if (personnel == null ||
        _personnelError != null ||
        !_formKey.currentState!.validate()) {
      return;
    }
    final now = DateTime.now();
    final submittedPersonnel = personnel
        .map(
          (person) => MosquePersonnelEntity(
            id: person.id,
            mosqueId: widget.mosque?.id ?? 0,
            role: person.role,
            name: person.nameController.text.trim(),
            phone: person.phoneController.text.trim().isEmpty
                ? null
                : person.phoneController.text.trim(),
            notes: person.notesController.text.trim().isEmpty
                ? null
                : person.notesController.text.trim(),
            createdAt: person.createdAt ?? now,
            updatedAt: now,
          ),
        )
        .toList();
    MosquePersonnelEntity? imam;
    for (final person in submittedPersonnel) {
      if (person.role == MosquePersonnelRole.imam) {
        imam = person;
        break;
      }
    }
    final mosque = widget.mosque;
    Navigator.of(context).pop(
      MosqueFormSubmission(
        mosque: MosqueEntity(
          id: mosque?.id,
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          district: _districtController.text.trim(),
          village: mosque?.village,
          latitude: mosque?.latitude,
          longitude: mosque?.longitude,
          imamName: imam?.name ?? '',
          imamPhone: imam?.phone ?? '',
          createdAt: mosque?.createdAt ?? now,
          updatedAt: now,
          isDeleted: mosque?.isDeleted ?? false,
        ),
        personnel: submittedPersonnel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final mosque = widget.mosque;
    return AppFormPage(
      title: mosque == null
          ? localization.addMosqueTitle
          : localization.editMosqueTitle,
      formKey: _formKey,
      canSave: _personnel != null && _personnelError == null,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: _save,
      children: [
        AppFormSection(
          title: localization.mosqueDetailsSection,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: localization.mosqueNameLabel,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.fieldRequired
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(labelText: localization.cityLabel),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.fieldRequired
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _districtController,
                decoration: InputDecoration(
                  labelText: localization.districtLabel,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.fieldRequired
                    : null,
              ),
            ],
          ),
        ),
        AppFormSection(
          title: localization.mosquePersonnelSection,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_loadingPersonnel)
                const Center(child: CircularProgressIndicator())
              else if (_personnelError != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _personnelError.toString(),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadPersonnel,
                      child: Text(localization.retryLabel),
                    ),
                  ],
                )
              else ...[
                for (final person in _personnel ?? const <_PersonnelEditor>[])
                  _buildPersonnelEditor(person, localization),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('add-mosque-personnel-imam'),
                      onPressed: () => _addPersonnel(MosquePersonnelRole.imam),
                      icon: const Icon(Icons.add),
                      label: Text(localization.addImamAction),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('add-mosque-personnel-agent'),
                      onPressed: () => _addPersonnel(MosquePersonnelRole.agent),
                      icon: const Icon(Icons.add),
                      label: Text(localization.addAgentAction),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonnelEditor(
    _PersonnelEditor person,
    AppLocalizations localization,
  ) {
    return Card(
      key: ValueKey(person.key),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<MosquePersonnelRole>(
                    initialValue: person.role,
                    decoration: InputDecoration(
                      labelText: localization.personRoleLabel,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: MosquePersonnelRole.imam,
                        child: Text(localization.imamRoleLabel),
                      ),
                      DropdownMenuItem(
                        value: MosquePersonnelRole.agent,
                        child: Text(localization.agentRoleLabel),
                      ),
                    ],
                    onChanged: (role) {
                      if (role != null) setState(() => person.role = role);
                    },
                  ),
                ),
                IconButton(
                  tooltip: localization.deleteButton,
                  onPressed: () => _removePersonnel(person),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: person.nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: localization.nameLabel),
              validator: (value) => value == null || value.trim().isEmpty
                  ? localization.fieldRequired
                  : null,
            ),
            const SizedBox(height: 12),
            AppPhoneFormField(
              controller: person.phoneController,
              label: localization.phoneLabel,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: person.notesController,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(labelText: localization.notesLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonnelEditor {
  static int _nextKey = 0;

  final int key = _nextKey++;
  final int? id;
  final DateTime? createdAt;
  MosquePersonnelRole role;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController notesController;

  _PersonnelEditor({
    this.id,
    this.createdAt,
    required this.role,
    String name = '',
    String phone = '',
    String notes = '',
  }) : nameController = TextEditingController(text: name),
       phoneController = TextEditingController(text: phone),
       notesController = TextEditingController(text: notes);

  factory _PersonnelEditor.fromEntity(MosquePersonnelEntity entity) {
    return _PersonnelEditor(
      id: entity.id,
      createdAt: entity.createdAt,
      role: entity.role,
      name: entity.name,
      phone: entity.phone ?? '',
      notes: entity.notes ?? '',
    );
  }

  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    notesController.dispose();
  }
}
