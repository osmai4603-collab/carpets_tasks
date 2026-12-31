class SettlementParty {
  final int id;
  final String name;

  const SettlementParty({required this.id, required this.name});
}

class SettlementEntry {
  final int id;
  final String partyType;
  final int partyId;
  final int missionId;
  final String entryKind;
  final double amount;
  final String currencyCode;
  final int effect;
  final DateTime? dueDate;
  final String source;
  final String? note;
  final DateTime createdAt;
  final int? reversesEntryId;
  final double allocatedAmount;

  const SettlementEntry({
    required this.id,
    required this.partyType,
    required this.partyId,
    required this.missionId,
    required this.entryKind,
    required this.amount,
    required this.currencyCode,
    required this.effect,
    required this.dueDate,
    required this.source,
    required this.note,
    required this.createdAt,
    required this.reversesEntryId,
    required this.allocatedAmount,
  });

  factory SettlementEntry.fromJson(Map<String, Object?> json) {
    return SettlementEntry(
      id: json['id'] as int,
      partyType: json['party_type'] as String,
      partyId: json['party_id'] as int,
      missionId: json['mission_id'] as int,
      entryKind: json['entry_kind'] as String,
      amount: (json['amount'] as num).toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'YER',
      effect: json['effect'] as int,
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date'] as String),
      source: json['source'] as String,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      reversesEntryId: json['reverses_entry_id'] as int?,
      allocatedAmount: (json['allocated_amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SettlementAuditEvent {
  final String eventType;
  final String source;
  final String? note;
  final DateTime createdAt;
  final double? amount;
  final String currencyCode;

  const SettlementAuditEvent({
    required this.eventType,
    required this.source,
    required this.note,
    required this.createdAt,
    required this.amount,
    required this.currencyCode,
  });

  factory SettlementAuditEvent.fromJson(Map<String, Object?> json) {
    return SettlementAuditEvent(
      eventType: json['event_type'] as String,
      source: json['source'] as String,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      amount: (json['amount'] as num?)?.toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'YER',
    );
  }
}

class LegacySettlementRecord {
  final String sourceTable;
  final int sourceRecordId;
  final String partyType;
  final int partyId;
  final int missionId;
  final String originalType;
  final double amount;
  final String currencyCode;
  final String? description;
  final DateTime? recordCreatedAt;
  final bool isDeleted;
  final DateTime? reviewedAt;
  final String? sourceReference;
  final String? reviewNote;

  const LegacySettlementRecord({
    required this.sourceTable,
    required this.sourceRecordId,
    required this.partyType,
    required this.partyId,
    required this.missionId,
    required this.originalType,
    required this.amount,
    required this.currencyCode,
    required this.description,
    required this.recordCreatedAt,
    required this.isDeleted,
    required this.reviewedAt,
    required this.sourceReference,
    required this.reviewNote,
  });

  factory LegacySettlementRecord.fromJson(Map<String, Object?> json) {
    return LegacySettlementRecord(
      sourceTable: json['source_table'] as String,
      sourceRecordId: json['source_record_id'] as int,
      partyType: json['party_type'] as String,
      partyId: json['party_id'] as int,
      missionId: json['mission_id'] as int,
      originalType: json['original_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'YER',
      description: json['description'] as String?,
      recordCreatedAt: json['record_created_at'] == null
          ? null
          : DateTime.parse(json['record_created_at'] as String),
      isDeleted: (json['is_deleted'] as int? ?? 0) == 1,
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      sourceReference: json['source_reference'] as String?,
      reviewNote: json['review_note'] as String?,
    );
  }
}

class SettlementAccount {
  final double due;
  final double paid;
  final double remaining;
  final double unallocated;
  final double overdue;

  const SettlementAccount({
    required this.due,
    required this.paid,
    required this.remaining,
    required this.unallocated,
    required this.overdue,
  });
}
