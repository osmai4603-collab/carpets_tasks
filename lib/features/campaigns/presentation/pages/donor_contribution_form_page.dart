import 'package:carpets_tasks/core/widgets/app_form_page.dart';
import 'package:carpets_tasks/core/widgets/currency_selector.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/donor_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_donor_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/repositories/campaigns_repository.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class DonorContributionFormArgs {
  final DonorEntity donor;
  final List<MissionEntity> missions;

  const DonorContributionFormArgs({
    required this.donor,
    required this.missions,
  });
}

class DonorContributionFormPage extends StatefulWidget {
  final DonorEntity donor;
  final List<MissionEntity> missions;
  final CampaignsRepository repository;

  const DonorContributionFormPage({
    super.key,
    required this.donor,
    required this.missions,
    required this.repository,
  });

  @override
  State<DonorContributionFormPage> createState() =>
      _DonorContributionFormPageState();
}

class _DonorContributionFormPageState extends State<DonorContributionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  int? _missionId;
  String _currencyCode = 'YER';
  MissionDonorEntity? _existing;
  bool _loading = false;
  bool _saving = false;
  String? _error;
  int _missionRequestGeneration = 0;

  @override
  void initState() {
    super.initState();
    if (widget.missions.isNotEmpty) {
      _missionId = widget.missions.first.id;
      _currencyCode = widget.missions.first.currencyCode;
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final missionId = _missionId;
    if (missionId == null) return;
    final requestGeneration = ++_missionRequestGeneration;
    setState(() {
      _loading = true;
      _error = null;
      _existing = null;
      _amountController.clear();
    });
    final result = await widget.repository.getMissionDonors(missionId);
    if (!mounted ||
        requestGeneration != _missionRequestGeneration ||
        missionId != _missionId) {
      return;
    }
    result.fold(
      (failure) => setState(() {
        _error = failure.message;
        _loading = false;
      }),
      (contributions) {
        final matches = contributions
            .where((item) => item.donorId == widget.donor.id)
            .toList();
        final matching = matches.isEmpty ? null : matches.first;
        setState(() {
          _existing = matching;
          _currencyCode =
              matching?.currencyCode ??
              widget.missions
                  .firstWhere((mission) => mission.id == missionId)
                  .currencyCode;
          _amountController.text =
              matching?.contributionAmount?.toString() ?? '';
          _loading = false;
        });
      },
    );
  }

  Future<void> _save(AppLocalizations localization) async {
    if (_saving || _missionId == null || !_formKey.currentState!.validate()) {
      return;
    }
    final amount = double.parse(_amountController.text.trim());
    setState(() {
      _saving = true;
      _error = null;
    });
    final now = DateTime.now().toIso8601String();
    final result = await widget.repository.addMissionDonor(
      MissionDonorEntity(
        id: _existing?.id ?? 0,
        missionId: _missionId!,
        donorId: widget.donor.id,
        contributionAmount: amount,
        currencyCode: _currencyCode,
        createdAt: _existing?.createdAt ?? now,
        updatedAt: now,
        isDeleted: false,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _error = failure.message;
        _saving = false;
      }),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AppFormPage(
      title: localization.donorContributionTitle,
      formKey: _formKey,
      isSaving: _saving,
      canSave: widget.missions.isNotEmpty && !_loading,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: () => _save(localization),
      children: [
        AppFormSection(
          title: localization.donorContributionTitle,
          child: Column(
            children: [
              if (widget.missions.isEmpty)
                Text(localization.donorNoCampaigns)
              else ...[
                DropdownButtonFormField<int>(
                  initialValue: _missionId,
                  decoration: InputDecoration(
                    labelText: localization.donorCampaignLabel,
                  ),
                  items: widget.missions
                      .map(
                        (mission) => DropdownMenuItem(
                          value: mission.id,
                          child: Text(mission.title),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value == null) return;
                          setState(() {
                            _missionId = value;
                            _currencyCode = widget.missions
                                .firstWhere((mission) => mission.id == value)
                                .currencyCode;
                          });
                          _loadExisting();
                        },
                ),
                const SizedBox(height: 16),
                CurrencySelector(
                  value: _currencyCode,
                  onChanged: (code) => setState(() => _currencyCode = code),
                ),
                const SizedBox(height: 16),
                AppNumericFormField(
                  controller: _amountController,
                  label: localization.donorContributionAmountLabel,
                  enabled: !_loading && !_saving,
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');
                    return amount == null || !amount.isFinite || amount < 0
                        ? localization.donorContributionInvalid
                        : null;
                  },
                ),
                if (_loading) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
