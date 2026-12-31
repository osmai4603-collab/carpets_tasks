import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/currency_selector.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/donor_entity.dart';
import '../../domain/entities/donor_reconciliation_entity.dart';
import '../../domain/entities/mission_donor_entity.dart';
import '../../domain/entities/mission_entity.dart';
import '../../domain/repositories/campaigns_repository.dart';
import '../cubit/donor_reconciliation_cubit.dart';
import '../cubit/donor_reconciliation_state.dart';
import '../cubit/donors_cubit.dart';
import '../cubit/donors_state.dart';
import '../cubit/missions_cubit.dart';
import '../cubit/missions_state.dart';

class DonorsManagementPage extends StatelessWidget {
  const DonorsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DonorsCubit>()),
        BlocProvider(create: (_) => sl<MissionsCubit>()),
        BlocProvider(create: (_) => sl<DonorReconciliationCubit>()),
      ],
      child: const _DonorsManagementView(),
    );
  }
}

class _DonorsManagementView extends StatefulWidget {
  const _DonorsManagementView();

  @override
  State<_DonorsManagementView> createState() => _DonorsManagementViewState();
}

class _DonorsManagementViewState extends State<_DonorsManagementView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DonorsCubit>().fetchDonors();
      context.read<MissionsCubit>().fetchMissions();
      context.read<DonorReconciliationCubit>().fetchReconciliations();
    });
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _showDonorForm([DonorEntity? donor]) async {
    final result = await showDialog<DonorEntity>(
      context: context,
      builder: (_) => _DonorFormDialog(donor: donor),
    );
    if (result == null || !mounted) return;
    final cubit = context.read<DonorsCubit>();
    if (donor == null) {
      await cubit.addDonor(result);
    } else {
      await cubit.updateDonor(result);
    }
  }

  Future<void> _deleteDonor(DonorEntity donor) async {
    final localization = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.deleteButton),
        content: Text(localization.donorDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(localization.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(localization.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<DonorsCubit>().deleteDonor(donor.id);
    }
  }

  Future<void> _showContributions(DonorEntity donor) async {
    final missionsState = context.read<MissionsCubit>().state;
    final localization = AppLocalizations.of(context);
    if (missionsState is MissionsError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(missionsState.message)));
      return;
    }
    if (missionsState is MissionsInitial || missionsState is MissionsLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.campaignsLoadingLabel)),
      );
      return;
    }
    if (missionsState is! MissionsLoaded) return;
    if (missionsState.missions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localization.donorNoCampaigns)));
      return;
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ContributionDialog(
        donor: donor,
        missions: missionsState.missions,
        repository: sl<CampaignsRepository>(),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.donorContributionSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(localization.donorManagementTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: localization.donorRecordsTab),
            Tab(text: localization.donorReviewTab),
          ],
        ),
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(AppIcons.back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDonorsTab(localization),
          _buildReconciliationTab(localization),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              key: const ValueKey('add-donor-button'),
              onPressed: () => _showDonorForm(),
              icon: const Icon(Icons.add),
              label: Text(localization.donorAddAction),
            )
          : FloatingActionButton(
              tooltip: localization.retryLabel,
              onPressed: () => context
                  .read<DonorReconciliationCubit>()
                  .fetchReconciliations(),
              child: Icon(Icons.refresh, color: colors.onPrimary),
            ),
    );
  }

  Widget _buildDonorsTab(AppLocalizations localization) {
    return BlocBuilder<DonorsCubit, DonorsState>(
      builder: (context, state) {
        if (state is DonorsLoading || state is DonorsInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is DonorsError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<DonorsCubit>().fetchDonors(),
          );
        }
        if (state is! DonorsLoaded || state.donors.isEmpty) {
          return Center(child: Text(localization.donorNoRecords));
        }
        return RefreshIndicator(
          onRefresh: context.read<DonorsCubit>().fetchDonors,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.donors.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final donor = state.donors[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            child: Text(
                              donor.name.isEmpty ? '?' : donor.name[0],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  donor.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(donor.phone),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: localization.editButton,
                            onPressed: () => _showDonorForm(donor),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: localization.deleteButton,
                            onPressed: () => _deleteDonor(donor),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      if (donor.notes?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 8),
                        Text(donor.notes!),
                      ],
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _showContributions(donor),
                        icon: const Icon(AppIcons.donors),
                        label: Text(localization.donorContributionAction),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildReconciliationTab(AppLocalizations localization) {
    return BlocBuilder<DonorReconciliationCubit, DonorReconciliationState>(
      builder: (context, state) {
        if (state is DonorReconciliationLoading ||
            state is DonorReconciliationInitial) {
          return Center(child: Text(localization.donorReconciliationLoading));
        }
        if (state is DonorReconciliationError) {
          return _ErrorView(
            message: state.message,
            onRetry: () =>
                context.read<DonorReconciliationCubit>().fetchReconciliations(),
          );
        }
        if (state is! DonorReconciliationLoaded || state.records.isEmpty) {
          return Center(child: Text(localization.donorReconciliationEmpty));
        }
        return RefreshIndicator(
          onRefresh: context
              .read<DonorReconciliationCubit>()
              .fetchReconciliations,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.records.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) =>
                _buildReconciliationCard(state.records[index], localization),
          ),
        );
      },
    );
  }

  Widget _buildReconciliationCard(
    DonorReconciliationEntity record,
    AppLocalizations localization,
  ) {
    final colors = Theme.of(context).colorScheme;
    final statusLabel = switch (record.status) {
      'matched' => localization.donorReconciliationMatched,
      'reviewed' => localization.donorReconciliationReviewed,
      _ => localization.donorReconciliationPending,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    record.missionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(statusLabel),
                  backgroundColor: record.status == 'pending'
                      ? colors.errorContainer
                      : colors.secondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _AmountLine(
              label: localization.donorReconciliationReferenceAmount,
              amount: record.missionDonorsAmount,
              currency: record.currencyCode,
            ),
            _AmountLine(
              label: localization.donorReconciliationComparedAmount,
              amount: record.receivedAmount,
              currency: record.currencyCode,
              missingAmount: localization.donorReconciliationMissingAmount,
            ),
            const SizedBox(height: 8),
            Text(localization.donorReconciliationSourceReference),
            Text(localization.donorReconciliationSourceCompared),
            if (record.reviewNote != null) ...[
              const SizedBox(height: 8),
              Text(record.reviewNote!),
            ],
            if (record.status == 'pending') ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonal(
                  onPressed: () => _requestReviewNote(record),
                  child: Text(localization.donorReconciliationMarkReviewed),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _requestReviewNote(DonorReconciliationEntity record) async {
    final localization = AppLocalizations.of(context);
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.donorReconciliationNoteTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: localization.donorReconciliationNoteHint,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? localization.donorReconciliationNoteRequired
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(localization.cancelButton),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: Text(localization.saveButton),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null || !mounted) return;
    final cubit = context.read<DonorReconciliationCubit>();
    await cubit.markReviewed(id: record.id, note: note);
    if (mounted && cubit.state is DonorReconciliationLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.donorReconciliationReviewSaved)),
      );
    }
  }
}

class _AmountLine extends StatelessWidget {
  final String label;
  final double? amount;
  final String currency;
  final String? missingAmount;

  const _AmountLine({
    required this.label,
    required this.amount,
    required this.currency,
    this.missingAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            amount == null
                ? (missingAmount ?? '')
                : '${amount!.toStringAsFixed(2)} $currency',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonorFormDialog extends StatefulWidget {
  final DonorEntity? donor;

  const _DonorFormDialog({this.donor});

  @override
  State<_DonorFormDialog> createState() => _DonorFormDialogState();
}

class _DonorFormDialogState extends State<_DonorFormDialog> {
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final donor = widget.donor;
    final now = DateTime.now().toIso8601String();
    Navigator.pop(
      context,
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
    return AlertDialog(
      title: Text(
        widget.donor == null
            ? localization.donorAddAction
            : localization.donorEditAction,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: localization.nameLabel),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.donorRequiredField
                    : null,
              ),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: localization.phoneLabel),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.donorRequiredField
                    : null,
              ),
              TextFormField(
                controller: _notesController,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(labelText: localization.notesLabel),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(localization.cancelButton),
        ),
        FilledButton(
          key: const ValueKey('save-donor-button'),
          onPressed: _save,
          child: Text(localization.saveButton),
        ),
      ],
    );
  }
}

class _ContributionDialog extends StatefulWidget {
  final DonorEntity donor;
  final List<MissionEntity> missions;
  final CampaignsRepository repository;

  const _ContributionDialog({
    required this.donor,
    required this.missions,
    required this.repository,
  });

  @override
  State<_ContributionDialog> createState() => _ContributionDialogState();
}

class _ContributionDialogState extends State<_ContributionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  int? _missionId;
  String _currencyCode = 'YER';
  MissionDonorEntity? _existing;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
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
    setState(() {
      _loading = true;
      _error = null;
      _existing = null;
      _amountController.clear();
    });
    final result = await widget.repository.getMissionDonors(missionId);
    if (!mounted) return;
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

  Future<void> _save() async {
    if (_missionId == null || !_formKey.currentState!.validate()) return;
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
      (_) => Navigator.pop(context, true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(localization.donorContributionTitle),
      content: widget.missions.isEmpty
          ? Text(localization.donorNoCampaigns)
          : Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  CurrencySelector(
                    value: _currencyCode,
                    onChanged: (code) => setState(() => _currencyCode = code),
                  ),
                  TextFormField(
                    controller: _amountController,
                    enabled: !_loading && !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: false,
                    ),
                    decoration: InputDecoration(
                      labelText: localization.donorContributionAmountLabel,
                    ),
                    validator: (value) {
                      final amount = double.tryParse(value?.trim() ?? '');
                      return amount == null || !amount.isFinite || amount < 0
                          ? localization.donorContributionInvalid
                          : null;
                    },
                  ),
                  if (_loading) const LinearProgressIndicator(),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(localization.cancelButton),
        ),
        if (widget.missions.isNotEmpty)
          FilledButton(
            onPressed: _loading || _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(localization.saveButton),
          ),
      ],
    );
  }
}
