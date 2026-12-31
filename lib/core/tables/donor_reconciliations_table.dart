final class DonorReconciliationsTable {
  static const DonorReconciliationsTable _instance =
      DonorReconciliationsTable._internal();
  factory DonorReconciliationsTable() => _instance;
  const DonorReconciliationsTable._internal();

  final String tableName = 'donor_reconciliations';
  final String id = 'id';
  final String missionId = 'mission_id';
  final String missionTitle = 'mission_title';
  final String missionDonorsAmount = 'mission_donors_amount';
  final String receivedAmount = 'received_amount';
  final String currencyCode = 'currency_code';
  final String referenceSource = 'reference_source';
  final String comparisonSource = 'comparison_source';
  final String status = 'status';
  final String reviewNote = 'review_note';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';

  final String eventsTableName = 'donor_reconciliation_events';
  final String eventId = 'id';
  final String reconciliationId = 'reconciliation_id';
  final String eventType = 'event_type';
  final String previousStatus = 'previous_status';
  final String newStatus = 'new_status';
  final String eventNote = 'note';
  final String eventCreatedAt = 'created_at';
}
