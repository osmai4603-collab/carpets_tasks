import 'package:intl/intl.dart';

import '../../../core/currency/currency_info.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/report_snapshot.dart';

class ReportColumn {
  final String key;
  final String label;

  const ReportColumn(this.key, this.label);
}

class ReportSectionPresentation {
  final String title;
  final List<ReportColumn> columns;
  final List<Map<String, Object?>> rows;

  const ReportSectionPresentation({
    required this.title,
    required this.columns,
    required this.rows,
  });
}

String reportTitle(ReportType type, AppLocalizations localization) =>
    switch (type) {
      ReportType.campaign => localization.reportCampaign,
      ReportType.costs => localization.reportCosts,
      ReportType.workerStatement => localization.reportWorkerStatement,
      ReportType.transporterStatement =>
        localization.reportTransporterStatement,
      ReportType.mosqueStatus => localization.reportMosqueStatus,
    };

List<ReportSectionPresentation> presentReport(
  ReportSnapshot snapshot,
  AppLocalizations localization,
) {
  return snapshot.sections.entries.map((entry) {
    final columns = switch (entry.key) {
      'campaign' => [
        ReportColumn('id', localization.reportRecordIdLabel),
        ReportColumn('title', localization.campaignTitleLabel),
        ReportColumn('status', localization.statusLabel),
        ReportColumn('budget', localization.campaignBudgetLabel),
        ReportColumn('received', localization.reportReceivedAmountLabel),
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('startDate', localization.reportStartDateLabel),
        ReportColumn('endDate', localization.reportEndDateLabel),
      ],
      'contributions' => [
        ReportColumn('donorName', localization.reportDonorNameLabel),
        ReportColumn('amount', localization.donorContributionAmountLabel),
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('createdAt', localization.addedDateLabel),
      ],
      'estimates' => [
        ReportColumn('carpetQuantity', localization.reportCarpetQuantityLabel),
        ReportColumn('carpetPricePerMeter', localization.carpetPricePerMeter),
        ReportColumn(
          'insulationQuantity',
          localization.reportInsulationQuantityLabel,
        ),
        ReportColumn(
          'insulationPricePerMeter',
          localization.insulationPricePerMeter,
        ),
        ReportColumn('glueQuantity', localization.reportGlueQuantityLabel),
        ReportColumn('gluePricePerUnit', localization.gluePricePerUnit),
        ReportColumn(
          'installationPricePerMeter',
          localization.installationPricePerMeter,
        ),
        ReportColumn('transportCost', localization.transportCost),
        ReportColumn('workerTransportCost', localization.workerTransportCost),
        ReportColumn('estimatedTotal', localization.reportEstimatedTotalLabel),
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('notes', localization.notesLabel),
      ],
      'purchases' => [
        ReportColumn('materialType', localization.reportMaterialTypeLabel),
        ReportColumn('quantity', localization.quantityLabel),
        ReportColumn('unitPrice', localization.reportUnitPriceLabel),
        ReportColumn('totalPrice', localization.reportTotalLabel),
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('supplierName', localization.reportSupplierLabel),
        ReportColumn('purchaseDate', localization.reportPurchaseDateLabel),
      ],
      'purchaseTotals' => [
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('total', localization.reportTotalLabel),
      ],
      'account' => [
        ReportColumn('partyName', localization.reportPartyNameLabel),
      ],
      'ledger' => [
        ReportColumn('createdAt', localization.addedDateLabel),
        ReportColumn('entryKind', localization.reportEntryKindLabel),
        ReportColumn('amount', localization.amountLabel),
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn(
          'allocatedAmount',
          localization.reportAllocatedAmountLabel,
        ),
        ReportColumn('dueDate', localization.settlementDueDate),
        ReportColumn('source', localization.reportSourceLabel),
        ReportColumn('note', localization.notesLabel),
      ],
      'balances' => [
        ReportColumn('currencyCode', localization.currencyCodeLabel),
        ReportColumn('due', localization.settlementDue),
        ReportColumn('paid', localization.settlementPaid),
        ReportColumn('remaining', localization.settlementRemaining),
        ReportColumn('unallocated', localization.settlementUnallocated),
        ReportColumn('overdue', localization.settlementOverdue),
      ],
      'mosques' => [
        ReportColumn('mosqueName', localization.mosqueNameLabel),
        ReportColumn('taskNumber', localization.taskNumberLabel),
        ReportColumn('taskStatus', localization.reportTaskStatusLabel),
        ReportColumn('priority', localization.priorityLabel),
        ReportColumn('carpetArea', localization.carpetAreaLabel),
        ReportColumn('insulationArea', localization.insulationAreaLabel),
        ReportColumn('glueCount', localization.glueCountLabel),
        ReportColumn(
          'deliveredCarpetArea',
          localization.reportDeliveredCarpetLabel,
        ),
        ReportColumn(
          'deliveredInsulationArea',
          localization.reportDeliveredInsulationLabel,
        ),
        ReportColumn(
          'deliveredGlueCount',
          localization.reportDeliveredGlueLabel,
        ),
        ReportColumn('dueDate', localization.settlementDueDate),
      ],
      'taskStatuses' => [
        ReportColumn('taskStatus', localization.reportTaskStatusLabel),
        ReportColumn('count', localization.reportStatusCountLabel),
      ],
      _ => const <ReportColumn>[],
    };
    return ReportSectionPresentation(
      title: _sectionTitle(entry.key, localization),
      columns: columns,
      rows: entry.value,
    );
  }).toList();
}

String _sectionTitle(String key, AppLocalizations localization) =>
    switch (key) {
      'campaign' => localization.reportSectionCampaign,
      'contributions' => localization.reportSectionContributions,
      'estimates' => localization.reportSectionEstimates,
      'purchases' => localization.reportSectionPurchases,
      'purchaseTotals' => localization.reportSectionPurchaseTotals,
      'account' => localization.reportSectionAccount,
      'ledger' => localization.reportSectionLedger,
      'balances' => localization.reportSectionBalances,
      'mosques' => localization.reportSectionMosques,
      'taskStatuses' => localization.reportSectionTaskStatuses,
      _ => key,
    };

String reportCellText({
  required String key,
  required Object? value,
  required Map<String, Object?> row,
  required String locale,
  required AppLocalizations localization,
}) {
  if (value == null) return '';
  if (key == 'currencyCode' && value is String) return value;
  if (key == 'status' && value is String) {
    return _missionStatus(value, localization);
  }
  if (key == 'taskStatus' && value is String) {
    return switch (value) {
      'pending' => localization.statusPending,
      'inProgress' => localization.statusInProgress,
      'completed' => localization.statusCompletedStatus,
      _ => value,
    };
  }
  if (key == 'entryKind' && value is String) {
    return value == 'obligation'
        ? localization.settlementObligation
        : localization.settlementPayment;
  }
  if (key == 'priority' && value is String) {
    return value == 'important'
        ? localization.priorityImportant
        : localization.priorityNormal;
  }
  if (key == 'materialType' && value is String) {
    return switch (value) {
      'carpet' => localization.materialCarpet,
      'insulation' => localization.materialInsulation,
      'glue' => localization.materialGlue,
      _ => value,
    };
  }
  if (value is num &&
      {
        'amount',
        'budget',
        'received',
        'carpetPricePerMeter',
        'insulationPricePerMeter',
        'gluePricePerUnit',
        'installationPricePerMeter',
        'transportCost',
        'workerTransportCost',
        'estimatedTotal',
        'unitPrice',
        'totalPrice',
        'total',
        'allocatedAmount',
        'due',
        'paid',
        'remaining',
        'unallocated',
        'overdue',
      }.contains(key)) {
    final currencyCode = row['currencyCode'];
    final code = currencyCode is String ? currencyCode : 'YER';
    return currencyInfoFor(code).format(value, locale);
  }
  if (value is String &&
      {
        'startDate',
        'endDate',
        'createdAt',
        'purchaseDate',
        'dueDate',
      }.contains(key)) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return DateFormat.yMd(locale).format(parsed);
  }
  return value.toString();
}

String _missionStatus(String value, AppLocalizations localization) =>
    switch (value) {
      'surveying' => localization.statusSurveying,
      'estimating' => localization.statusEstimating,
      'pendingApproval' => localization.statusPendingApproval,
      'approved' => localization.statusApproved,
      'purchasing' => localization.statusPurchasing,
      'executing' => localization.statusExecuting,
      'settling' => localization.statusSettling,
      'completed' => localization.statusCompleted,
      'canceled' => localization.statusCanceled,
      _ => value,
    };
