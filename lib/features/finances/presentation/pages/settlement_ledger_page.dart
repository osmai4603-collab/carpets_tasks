import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../init_dependencies.dart';
import '../../../../core/currency/currency_info.dart';
import '../../../../core/routing/app_route_keys.dart';
import '../../../../core/widgets/app_form_page.dart'
    show AppFormPage, AppFormSection, AppNumericFormField;
import '../../../../core/widgets/currency_selector.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/datasources/settlement_ledger_data_source.dart';
import '../../domain/entities/settlement_ledger_entity.dart';

class SettlementLedgerRouteArgs {
  final int missionId;
  final String campaignName;

  const SettlementLedgerRouteArgs({
    required this.missionId,
    required this.campaignName,
  });
}

class SettlementEntryFormRouteArgs {
  final String partyType;

  const SettlementEntryFormRouteArgs({required this.partyType});
}

class SettlementLedgerPage extends StatefulWidget {
  final int missionId;
  final String campaignName;

  const SettlementLedgerPage({
    super.key,
    required this.missionId,
    required this.campaignName,
  });

  @override
  State<SettlementLedgerPage> createState() => _SettlementLedgerPageState();
}

class _SettlementLedgerPageState extends State<SettlementLedgerPage> {
  final _dataSource = sl<SettlementLedgerDataSource>();
  String _partyType = 'worker';
  List<SettlementParty> _parties = const [];
  int? _partyId;
  List<SettlementEntry> _entries = const [];
  List<SettlementAuditEvent> _auditEvents = const [];
  List<LegacySettlementRecord> _historicalRecords = const [];
  Map<String, SettlementAccount> _accounts = const {};
  bool _loading = true;
  String? _error;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final generation = ++_loadGeneration;
    setState(() {
      _loading = true;
      _error = null;
      _accounts = const {};
      _entries = const [];
      _auditEvents = const [];
      _historicalRecords = const [];
    });
    try {
      final parties = await _dataSource.getParties(_partyType);
      final partyId = parties.any((party) => party.id == _partyId)
          ? _partyId
          : parties.isEmpty
          ? null
          : parties.first.id;
      List<SettlementEntry> entries = const [];
      List<SettlementAuditEvent> auditEvents = const [];
      List<LegacySettlementRecord> historicalRecords = const [];
      Map<String, SettlementAccount> accounts = const {};
      if (partyId != null) {
        entries = await _dataSource.getEntries(
          partyType: _partyType,
          partyId: partyId,
          missionId: widget.missionId,
        );
        accounts = await _dataSource.getAccountsByCurrency(
          partyType: _partyType,
          partyId: partyId,
          missionId: widget.missionId,
        );
        auditEvents = await _dataSource.getAuditEvents(
          partyType: _partyType,
          partyId: partyId,
          missionId: widget.missionId,
        );
        historicalRecords = await _dataSource.getHistoricalRecords(
          partyType: _partyType,
          partyId: partyId,
          missionId: widget.missionId,
        );
      }
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _parties = parties;
        _partyId = partyId;
        _entries = entries;
        _auditEvents = auditEvents;
        _historicalRecords = historicalRecords;
        _accounts = accounts;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _selectPartyType(String partyType) async {
    setState(() {
      _partyType = partyType;
      _partyId = null;
    });
    await _refresh();
  }

  Future<void> _selectParty(int? partyId) async {
    setState(() => _partyId = partyId);
    await _refresh();
  }

  Future<void> _addEntry() async {
    final localization = AppLocalizations.of(context);
    final form = await _showEntryForm();
    if (!mounted || form == null || _partyId == null) return;
    final requestKey =
        'settlement-${DateTime.now().microsecondsSinceEpoch}-'
        '${Random.secure().nextInt(1 << 32)}';
    try {
      await _dataSource.addEntry(
        partyType: _partyType,
        partyId: _partyId!,
        missionId: widget.missionId,
        entryKind: form.kind,
        amount: form.amount,
        currencyCode: form.currencyCode,
        dueDate: form.dueDate,
        idempotencyKey: requestKey,
        source: form.source,
        note: form.note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localization.settlementSaved)));
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  Future<SettlementEntryFormResult?> _showEntryForm() {
    return Navigator.of(context).pushNamed<SettlementEntryFormResult>(
      AppRouteKeys.settlementEntryForm,
      arguments: SettlementEntryFormRouteArgs(partyType: _partyType),
    );
  }

  Future<void> _reverseEntry(SettlementEntry entry) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _SettlementReverseDialog(),
    );
    if (!mounted || reason == null) return;
    try {
      await _dataSource.reverseEntry(
        entryId: entry.id,
        idempotencyKey:
            'reverse-${entry.id}-${DateTime.now().microsecondsSinceEpoch}',
        source: 'manual_correction',
        reason: reason,
      );
      await _refresh();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _reviewHistoricalRecord(LegacySettlementRecord record) async {
    final review = await showDialog<_HistoricalReviewResult>(
      context: context,
      builder: (_) => const _SettlementHistoricalReviewDialog(),
    );
    if (!mounted || review == null) return;
    try {
      await _dataSource.recordHistoricalReview(
        record: record,
        sourceReference: review.sourceReference,
        reviewNote: review.note,
      );
      await _refresh();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error.toString())));
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(localization.settlementLedgerTitle),
            Text(
              widget.campaignName,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: colors.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  localization.settlementLegacyNotice,
                  style: TextStyle(color: colors.onTertiaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'worker',
                  label: Text(localization.settlementWorker),
                  icon: const Icon(Icons.person_outline),
                ),
                ButtonSegment(
                  value: 'transporter',
                  label: Text(localization.settlementTransporter),
                  icon: const Icon(Icons.local_shipping_outlined),
                ),
              ],
              selected: {_partyType},
              onSelectionChanged: (selection) =>
                  _selectPartyType(selection.single),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _parties.any((party) => party.id == _partyId)
                  ? _partyId
                  : null,
              decoration: InputDecoration(
                labelText: _partyType == 'worker'
                    ? localization.settlementWorker
                    : localization.settlementTransporter,
              ),
              items: _parties
                  .map(
                    (party) => DropdownMenuItem(
                      value: party.id,
                      child: Text(party.name),
                    ),
                  )
                  .toList(),
              onChanged: _selectParty,
            ),
            if (_accounts.isNotEmpty) ...[
              const SizedBox(height: 12),
              ..._accounts.entries.map(
                (entry) => _AccountSummary(
                  account: entry.value,
                  currencyCode: entry.key,
                  locale: locale,
                ),
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _partyId == null || _loading ? null : _addEntry,
              icon: const Icon(Icons.add),
              label: Text(localization.settlementAddEntry),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: ListTile(
                  title: Text(_error!, style: TextStyle(color: colors.error)),
                  trailing: IconButton(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              )
            else if (_partyId == null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(localization.settlementPartyRequired),
              )
            else if (_entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(localization.settlementNoEntries),
              )
            else
              ..._buildEntryCards(localization, locale),
            if (!_loading && _historicalRecords.isNotEmpty)
              _buildHistoricalReviews(localization, locale),
            if (!_loading && _partyId != null && _auditEvents.isNotEmpty)
              _buildAuditHistory(localization, locale),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildEntryCards(AppLocalizations localization, String locale) {
    final reversedIds = _entries
        .where((entry) => entry.reversesEntryId != null)
        .map((entry) => entry.reversesEntryId!)
        .toSet();
    return _entries.map((entry) {
      final reversed = entry.effect < 0 || reversedIds.contains(entry.id);
      final kind = entry.entryKind == 'obligation'
          ? entry.partyType == 'worker'
                ? localization.settlementWorkerEarning
                : localization.settlementTransporterCharge
          : entry.partyType == 'worker'
          ? localization.settlementWorkerAdvance
          : localization.settlementTransporterPayment;
      final amount = currencyInfoFor(
        entry.currencyCode,
      ).format(entry.amount, locale);
      String formatAmount(double value) =>
          currencyInfoFor(entry.currencyCode).format(value, locale);
      final unallocated = (entry.amount - entry.allocatedAmount).clamp(
        0.0,
        double.infinity,
      );
      return Card(
        child: ListTile(
          title: Text(
            '${entry.effect < 0 ? '${localization.settlementReversalEntry} · ' : ''}'
            '$kind · $amount',
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.dueDate != null)
                Text(
                  '${localization.settlementDueDate}: '
                  '${DateFormat.yMd(locale).format(entry.dueDate!)}',
                ),
              Text('${localization.settlementReviewSource}: ${entry.source}'),
              Text(
                '${localization.settlementPaid}: '
                '${formatAmount(entry.allocatedAmount)} · '
                '${entry.entryKind == 'obligation' ? localization.settlementRemaining : localization.settlementUnallocated}: '
                '${formatAmount(unallocated)}',
              ),
              if (entry.note?.isNotEmpty == true) Text(entry.note!),
              Text(DateFormat.yMd(locale).add_Hm().format(entry.createdAt)),
              if (entry.reversesEntryId != null)
                Text(localization.settlementReverse),
            ],
          ),
          isThreeLine: true,
          trailing: entry.effect == 1 && !reversed
              ? IconButton(
                  tooltip: localization.settlementReverse,
                  icon: const Icon(Icons.undo),
                  onPressed: () => _reverseEntry(entry),
                )
              : null,
        ),
      );
    }).toList();
  }

  Widget _buildAuditHistory(AppLocalizations localization, String locale) {
    String eventLabel(String eventType) => switch (eventType) {
      'entry_created' => localization.settlementAuditEntryCreated,
      'entry_reversed' => localization.settlementAuditEntryReversed,
      'allocation_created' => localization.settlementAuditAllocationCreated,
      'allocation_reversed' => localization.settlementAuditAllocationReversed,
      'historical_review_recorded' =>
        localization.settlementAuditHistoricalReviewRecorded,
      _ => eventType,
    };
    return Card(
      child: ExpansionTile(
        title: Text(localization.settlementAuditHistory),
        children: _auditEvents
            .map(
              (event) => ListTile(
                title: Text(eventLabel(event.eventType)),
                subtitle: Text(
                  [
                    event.source,
                    if (event.note?.isNotEmpty == true) event.note!,
                    DateFormat.yMd(locale).add_Hm().format(event.createdAt),
                  ].join(' · '),
                ),
                trailing: event.amount == null
                    ? null
                    : Text(
                        currencyInfoFor(
                          event.currencyCode,
                        ).format(event.amount!, locale),
                      ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildHistoricalReviews(AppLocalizations localization, String locale) {
    return Card(
      child: ExpansionTile(
        title: Text(localization.settlementHistoricalReview),
        children: _historicalRecords
            .map(
              (record) => ListTile(
                title: Text(
                  '${localization.settlementOriginalType}: '
                  '${record.originalType} · '
                  '${currencyInfoFor(record.currencyCode).format(record.amount, locale)}',
                ),
                subtitle: Text(
                  [
                    '${record.sourceTable} #${record.sourceRecordId}',
                    if (record.description?.isNotEmpty == true)
                      record.description!,
                    if (record.recordCreatedAt != null)
                      DateFormat.yMd(
                        locale,
                      ).add_Hm().format(record.recordCreatedAt!),
                    if (record.isDeleted) localization.settlementDeletedRecord,
                    if (record.reviewedAt == null)
                      localization.settlementNotReviewed
                    else ...[
                      '${localization.settlementReviewed}: '
                          '${DateFormat.yMd(locale).add_Hm().format(record.reviewedAt!)}',
                      '${record.sourceReference}: ${record.reviewNote}',
                    ],
                  ].join(' · '),
                ),
                trailing: record.reviewedAt == null
                    ? TextButton(
                        onPressed: () => _reviewHistoricalRecord(record),
                        child: Text(localization.settlementReviewAction),
                      )
                    : null,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _AccountSummary extends StatelessWidget {
  final SettlementAccount account;
  final String currencyCode;
  final String locale;

  const _AccountSummary({
    required this.account,
    required this.currencyCode,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final values = [
      (localization.settlementDue, account.due),
      (localization.settlementPaid, account.paid),
      (localization.settlementRemaining, account.remaining),
      (localization.settlementOverdue, account.overdue),
      (localization.settlementUnallocated, account.unallocated),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: values
              .map(
                (value) => SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value.$1),
                      Text(
                        currencyInfoFor(currencyCode).format(value.$2, locale),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class SettlementEntryFormResult {
  final String kind;
  final double amount;
  final String currencyCode;
  final DateTime? dueDate;
  final String source;
  final String? note;

  const SettlementEntryFormResult({
    required this.kind,
    required this.amount,
    required this.currencyCode,
    required this.dueDate,
    required this.source,
    required this.note,
  });
}

class SettlementEntryFormPage extends StatefulWidget {
  final String partyType;

  const SettlementEntryFormPage({super.key, required this.partyType});

  @override
  State<SettlementEntryFormPage> createState() =>
      _SettlementEntryFormPageState();
}

class _SettlementEntryFormPageState extends State<SettlementEntryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _noteController = TextEditingController();
  String _kind = 'obligation';
  String _currencyCode = 'YER';
  DateTime _dueDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppFormPage(
      title: localization.settlementAddEntry,
      formKey: _formKey,
      saveLabel: localization.settlementSave,
      cancelLabel: localization.cancelButton,
      onSave: () {
        if (!_formKey.currentState!.validate()) return;
        Navigator.of(context).pop(
          SettlementEntryFormResult(
            kind: _kind,
            amount: double.parse(_amountController.text.trim()),
            currencyCode: _currencyCode,
            dueDate: _kind == 'obligation' ? _dueDate : null,
            source: _sourceController.text.trim(),
            note: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          ),
        );
      },
      children: [
        AppFormSection(
          title: localization.settlementAddEntry,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _kind,
                decoration: InputDecoration(
                  labelText: localization.settlementEntryType,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'obligation',
                    child: Text(
                      widget.partyType == 'worker'
                          ? localization.settlementWorkerEarning
                          : localization.settlementTransporterCharge,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'payment',
                    child: Text(
                      widget.partyType == 'worker'
                          ? localization.settlementWorkerAdvance
                          : localization.settlementTransporterPayment,
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _kind = value);
                },
              ),
              AppNumericFormField(
                controller: _amountController,
                label: localization.settlementAmount,
                validator: (value) {
                  final amount = double.tryParse(value ?? '');
                  return amount == null || !amount.isFinite || amount <= 0
                      ? localization.settlementAmountInvalid
                      : null;
                },
              ),
              CurrencySelector(
                value: _currencyCode,
                onChanged: (code) => setState(() => _currencyCode = code),
              ),
              if (_kind == 'obligation')
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(localization.settlementDueDate),
                  subtitle: Text(DateFormat.yMd(locale).format(_dueDate)),
                  trailing: const Icon(Icons.calendar_month_outlined),
                  onTap: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: _dueDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2200),
                    );
                    if (selected != null) setState(() => _dueDate = selected);
                  },
                ),
              TextFormField(
                controller: _sourceController,
                textDirection: ui.TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: localization.settlementReviewSource,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? localization.fieldRequired
                    : null,
              ),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: localization.settlementNote,
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettlementReverseDialog extends StatefulWidget {
  const _SettlementReverseDialog();

  @override
  State<_SettlementReverseDialog> createState() =>
      _SettlementReverseDialogState();
}

class _SettlementReverseDialogState extends State<_SettlementReverseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(localization.settlementReverse),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localization.settlementReverseConfirm),
            TextFormField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: localization.settlementReverseReason,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? localization.fieldRequired
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localization.cancelButton),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_reasonController.text.trim());
            }
          },
          child: Text(localization.settlementReverse),
        ),
      ],
    );
  }
}

class _HistoricalReviewResult {
  final String sourceReference;
  final String note;

  const _HistoricalReviewResult({
    required this.sourceReference,
    required this.note,
  });
}

class _SettlementHistoricalReviewDialog extends StatefulWidget {
  const _SettlementHistoricalReviewDialog();

  @override
  State<_SettlementHistoricalReviewDialog> createState() =>
      _SettlementHistoricalReviewDialogState();
}

class _SettlementHistoricalReviewDialogState
    extends State<_SettlementHistoricalReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _sourceController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(localization.settlementReviewAction),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localization.settlementLegacyNotice),
            TextFormField(
              controller: _sourceController,
              textDirection: ui.TextDirection.ltr,
              decoration: InputDecoration(
                labelText: localization.settlementReviewSource,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? localization.fieldRequired
                  : null,
            ),
            TextFormField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: localization.settlementReviewNote,
              ),
              maxLines: 3,
              validator: (value) => value == null || value.trim().isEmpty
                  ? localization.fieldRequired
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localization.cancelButton),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              _HistoricalReviewResult(
                sourceReference: _sourceController.text.trim(),
                note: _noteController.text.trim(),
              ),
            );
          },
          child: Text(localization.settlementSave),
        ),
      ],
    );
  }
}
