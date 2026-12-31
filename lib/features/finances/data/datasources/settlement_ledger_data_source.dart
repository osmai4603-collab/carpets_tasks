import 'package:sqlite3/sqlite3.dart';

import '../../../../core/database/sqlite_service.dart';
import '../../domain/entities/settlement_ledger_entity.dart';

class SettlementLedgerDataSource {
  static const _epsilon = 0.000001;

  final Future<Database> Function() _databaseProvider;

  SettlementLedgerDataSource(
    SqliteService sqliteService, {
    Future<Database> Function()? databaseProvider,
  }) : _databaseProvider = databaseProvider ?? (() => sqliteService.database);

  Future<List<SettlementParty>> getParties(String partyType) async {
    final db = await _databaseProvider();
    final table = switch (partyType) {
      'worker' => 'workers',
      'transporter' => 'transporters',
      _ => throw ArgumentError.value(partyType, 'partyType'),
    };
    final rows = db.select(
      'SELECT id, name FROM $table WHERE is_deleted = 0 ORDER BY name COLLATE NOCASE',
    );
    return rows
        .map(
          (row) => SettlementParty(
            id: row['id'] as int,
            name: row['name'] as String,
          ),
        )
        .toList();
  }

  Future<List<SettlementEntry>> getEntries({
    required String partyType,
    required int partyId,
    required int missionId,
  }) async {
    final db = await _databaseProvider();
    final rows = db.select(
      '''
      SELECT e.*,
        COALESCE((
          SELECT SUM(CASE WHEN a.event_type = 'allocation'
            THEN a.amount ELSE -a.amount END)
          FROM settlement_allocation_events a
          WHERE (a.payment_entry_id = e.id OR a.obligation_entry_id = e.id)
            AND EXISTS (
              SELECT 1
              FROM settlement_entries payment
              JOIN settlement_entries obligation
                ON obligation.id = a.obligation_entry_id
              WHERE payment.id = a.payment_entry_id
                AND payment.currency_code = e.currency_code
                AND obligation.currency_code = e.currency_code
            )
        ), 0) AS allocated_amount
      FROM settlement_entries e
      WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = ?
      ORDER BY e.created_at DESC, e.id DESC
      ''',
      [partyType, partyId, missionId],
    );
    return rows.map(SettlementEntry.fromJson).toList();
  }

  Future<List<SettlementAuditEvent>> getAuditEvents({
    required String partyType,
    required int partyId,
    required int missionId,
  }) async {
    final db = await _databaseProvider();
    final rows = db.select(
      '''
      SELECT a.event_type, a.source, a.note, a.created_at,
        allocation.amount AS amount,
        COALESCE(entry.currency_code, payment.currency_code,
          obligation.currency_code, 'YER') AS currency_code
      FROM settlement_audit_events a
      LEFT JOIN settlement_entries entry ON entry.id = a.entry_id
      LEFT JOIN settlement_history_reviews review
        ON review.id = a.history_review_id
      LEFT JOIN settlement_allocation_events allocation
        ON allocation.id = a.allocation_event_id
      LEFT JOIN settlement_entries payment
        ON payment.id = allocation.payment_entry_id
      LEFT JOIN settlement_entries obligation
        ON obligation.id = allocation.obligation_entry_id
      WHERE (
        entry.party_type = ? AND entry.party_id = ? AND entry.mission_id = ?
      ) OR a.allocation_event_id IN (
        SELECT event.id
        FROM settlement_allocation_events event
        JOIN settlement_entries payment ON payment.id = event.payment_entry_id
        WHERE payment.party_type = ? AND payment.party_id = ?
          AND payment.mission_id = ?
      ) OR (
        review.party_type = ? AND review.party_id = ? AND review.mission_id = ?
      )
      ORDER BY a.created_at DESC, a.id DESC
      ''',
      [
        partyType,
        partyId,
        missionId,
        partyType,
        partyId,
        missionId,
        partyType,
        partyId,
        missionId,
      ],
    );
    return rows.map(SettlementAuditEvent.fromJson).toList();
  }

  Future<List<LegacySettlementRecord>> getHistoricalRecords({
    required String partyType,
    required int partyId,
    required int missionId,
  }) async {
    final partyTable = switch (partyType) {
      'worker' => 'worker_transactions',
      'transporter' => 'transporter_transactions',
      _ => throw ArgumentError.value(partyType, 'partyType'),
    };
    final partyColumn = partyType == 'worker' ? 'worker_id' : 'transporter_id';
    final db = await _databaseProvider();
    final rows = db.select(
      '''
      SELECT legacy.*, review.reviewed_at, review.source_reference,
        review.review_note
      FROM (
        SELECT '$partyTable' AS source_table, id AS source_record_id,
          '$partyType' AS party_type, $partyColumn AS party_id, mission_id,
          type AS original_type, amount, description,
          currency_code, created_at AS record_created_at, is_deleted
        FROM $partyTable
        WHERE $partyColumn = ? AND mission_id = ?
      ) legacy
      LEFT JOIN settlement_history_reviews review
        ON review.source_table = legacy.source_table
        AND review.source_record_id = legacy.source_record_id
      ORDER BY legacy.record_created_at DESC, legacy.source_record_id DESC
      ''',
      [partyId, missionId],
    );
    return rows.map(LegacySettlementRecord.fromJson).toList();
  }

  Future<void> recordHistoricalReview({
    required LegacySettlementRecord record,
    required String sourceReference,
    required String reviewNote,
  }) async {
    if (sourceReference.trim().isEmpty || reviewNote.trim().isEmpty) {
      throw ArgumentError('A source reference and review note are required.');
    }
    final partyColumn = switch (record.sourceTable) {
      'worker_transactions' when record.partyType == 'worker' => 'worker_id',
      'transporter_transactions' when record.partyType == 'transporter' =>
        'transporter_id',
      _ => throw ArgumentError('Unsupported historical financial record.'),
    };
    final db = await _databaseProvider();
    db.execute('BEGIN IMMEDIATE');
    try {
      final existing = db.select(
        '''
        SELECT * FROM settlement_history_reviews
        WHERE source_table = ? AND source_record_id = ?
        ''',
        [record.sourceTable, record.sourceRecordId],
      );
      if (existing.isNotEmpty) {
        final row = existing.single;
        if (row['party_type'] != record.partyType ||
            row['party_id'] != record.partyId ||
            row['mission_id'] != record.missionId ||
            row['source_reference'] != sourceReference.trim() ||
            row['review_note'] != reviewNote.trim()) {
          throw StateError(
            'This historical record already has a different review.',
          );
        }
        db.execute('COMMIT');
        return;
      }
      final sourceRows = db.select(
        'SELECT $partyColumn AS party_id, mission_id, type, amount, currency_code, '
        'description, created_at, is_deleted FROM ${record.sourceTable} '
        'WHERE id = ?',
        [record.sourceRecordId],
      );
      final sourceCreatedAt = sourceRows.isEmpty
          ? null
          : DateTime.parse(sourceRows.single['created_at'] as String);
      if (sourceRows.isEmpty ||
          sourceRows.single['party_id'] != record.partyId ||
          sourceRows.single['mission_id'] != record.missionId ||
          sourceRows.single['type'] != record.originalType ||
          sourceRows.single['currency_code'] != record.currencyCode ||
          ((sourceRows.single['amount'] as num).toDouble() - record.amount)
                  .abs() >
              _epsilon ||
          sourceRows.single['description'] != record.description ||
          sourceCreatedAt == null ||
          record.recordCreatedAt == null ||
          !sourceCreatedAt.isAtSameMomentAs(record.recordCreatedAt!) ||
          ((sourceRows.single['is_deleted'] as int? ?? 0) == 1) !=
              record.isDeleted) {
        throw StateError('The historical record no longer matches its source.');
      }
      final reviewedAt = DateTime.now().toLocal().toIso8601String();
      db.execute(
        '''
        INSERT INTO settlement_history_reviews (
          source_table, source_record_id, party_type, party_id, mission_id,
          source_reference, review_note, reviewed_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          record.sourceTable,
          record.sourceRecordId,
          record.partyType,
          record.partyId,
          record.missionId,
          sourceReference.trim(),
          reviewNote.trim(),
          reviewedAt,
        ],
      );
      final reviewId = db.lastInsertRowId;
      _insertAudit(
        db,
        eventType: 'historical_review_recorded',
        historyReviewId: reviewId,
        source: sourceReference.trim(),
        note: reviewNote.trim(),
      );
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      _rollback(db, error, stackTrace);
    }
  }

  Future<SettlementAccount> getAccount({
    required String partyType,
    required int partyId,
    required int missionId,
  }) async {
    final accounts = await getAccountsByCurrency(
      partyType: partyType,
      partyId: partyId,
      missionId: missionId,
    );
    if (accounts.length > 1) {
      throw StateError('Settlement balances must be read per currency.');
    }
    return accounts.values.isEmpty
        ? const SettlementAccount(
            due: 0,
            paid: 0,
            remaining: 0,
            unallocated: 0,
            overdue: 0,
          )
        : accounts.values.single;
  }

  Future<Map<String, SettlementAccount>> getAccountsByCurrency({
    required String partyType,
    required int partyId,
    required int missionId,
  }) async {
    final db = await _databaseProvider();
    final entries = db.select(
      '''
      SELECT e.*
      FROM settlement_entries e
      LEFT JOIN settlement_entries r ON r.reverses_entry_id = e.id
      WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = ?
        AND e.effect = 1 AND r.id IS NULL
      ''',
      [partyType, partyId, missionId],
    );
    final allocationRows = db.select(
      '''
      SELECT payment.currency_code, a.payment_entry_id, a.obligation_entry_id,
        SUM(CASE WHEN a.event_type = 'allocation' THEN a.amount ELSE -a.amount END)
          AS amount
      FROM settlement_allocation_events a
      JOIN settlement_entries p ON p.id = a.payment_entry_id
      JOIN settlement_entries payment ON payment.id = a.payment_entry_id
      JOIN settlement_entries obligation ON obligation.id = a.obligation_entry_id
      WHERE p.party_type = ? AND p.party_id = ? AND p.mission_id = ?
        AND payment.currency_code = obligation.currency_code
      GROUP BY payment.currency_code, a.payment_entry_id, a.obligation_entry_id
      ''',
      [partyType, partyId, missionId],
    );

    final allocatedByCurrency = <String, Map<int, double>>{};
    final allocatedToCurrency = <String, Map<int, double>>{};
    for (final row in allocationRows) {
      final currencyCode = row['currency_code'] as String;
      final amount = (row['amount'] as num).toDouble();
      allocatedByCurrency
          .putIfAbsent(currencyCode, () => {})
          .update(
            row['payment_entry_id'] as int,
            (current) => current + amount,
            ifAbsent: () => amount,
          );
      allocatedToCurrency
          .putIfAbsent(currencyCode, () => {})
          .update(
            row['obligation_entry_id'] as int,
            (current) => current + amount,
            ifAbsent: () => amount,
          );
    }

    final entriesByCurrency = <String, List<Row>>{};
    for (final entry in entries) {
      final currencyCode = entry['currency_code'] as String;
      entriesByCurrency.putIfAbsent(currencyCode, () => []).add(entry);
    }
    final today = DateTime.now();
    final result = <String, SettlementAccount>{};
    for (final entry in entriesByCurrency.entries) {
      var due = 0.0;
      var paid = 0.0;
      var unallocated = 0.0;
      var overdue = 0.0;
      for (final row in entry.value) {
        final kind = row['entry_kind'] as String;
        final amount = (row['amount'] as num).toDouble();
        final id = row['id'] as int;
        if (kind == 'obligation') {
          due += amount;
          final outstanding =
              amount - (allocatedToCurrency[entry.key]?[id] ?? 0.0);
          if (outstanding < -_epsilon) {
            throw StateError('An obligation has been over-allocated.');
          }
          if (outstanding > _epsilon) {
            final date = DateTime.parse(row['due_date'] as String);
            if (DateTime(
              date.year,
              date.month,
              date.day,
            ).isBefore(DateTime(today.year, today.month, today.day))) {
              overdue += outstanding;
            }
          }
        } else {
          final allocated = allocatedByCurrency[entry.key]?[id] ?? 0.0;
          paid += allocated;
          final available = amount - allocated;
          if (available < -_epsilon) {
            throw StateError('A payment has been over-allocated.');
          }
          if (available > _epsilon) unallocated += available;
        }
      }
      if (paid > due + _epsilon) {
        throw StateError('Allocated payments exceed the account obligations.');
      }
      result[entry.key] = SettlementAccount(
        due: due,
        paid: paid,
        remaining: (due - paid).clamp(0.0, double.infinity),
        unallocated: unallocated,
        overdue: overdue,
      );
    }
    return result;
  }

  Future<int> addEntry({
    required String partyType,
    required int partyId,
    required int missionId,
    required String entryKind,
    required double amount,
    required String idempotencyKey,
    required String source,
    String currencyCode = 'YER',
    DateTime? dueDate,
    String? note,
  }) async {
    _validateEntry(
      partyType: partyType,
      partyId: partyId,
      missionId: missionId,
      entryKind: entryKind,
      amount: amount,
      currencyCode: currencyCode,
      dueDate: dueDate,
      idempotencyKey: idempotencyKey,
      source: source,
    );
    final db = await _databaseProvider();
    db.execute('BEGIN IMMEDIATE');
    try {
      final existing = db.select(
        'SELECT * FROM settlement_entries WHERE idempotency_key = ?',
        [idempotencyKey],
      );
      if (existing.isNotEmpty) {
        final row = existing.single;
        _verifySameRequest(
          row,
          partyType: partyType,
          partyId: partyId,
          missionId: missionId,
          entryKind: entryKind,
          amount: amount,
          currencyCode: currencyCode,
          dueDate: dueDate,
          source: source,
          note: note,
        );
        db.execute('COMMIT');
        return row['id'] as int;
      }

      _validateAccountExists(db, partyType, partyId, missionId);
      final id = _insertEntry(
        db,
        partyType: partyType,
        partyId: partyId,
        missionId: missionId,
        entryKind: entryKind,
        amount: amount,
        currencyCode: currencyCode,
        effect: 1,
        dueDate: dueDate,
        source: source,
        note: note,
        idempotencyKey: idempotencyKey,
      );
      _insertAudit(
        db,
        eventType: 'entry_created',
        entryId: id,
        source: source,
        note: note,
      );
      _rebalance(
        db,
        partyType: partyType,
        partyId: partyId,
        missionId: missionId,
        currencyCode: currencyCode,
      );
      db.execute('COMMIT');
      return id;
    } catch (error, stackTrace) {
      _rollback(db, error, stackTrace);
    }
  }

  Future<void> reverseEntry({
    required int entryId,
    required String idempotencyKey,
    required String source,
    required String reason,
  }) async {
    if (entryId <= 0 ||
        idempotencyKey.trim().isEmpty ||
        source.trim().isEmpty ||
        reason.trim().isEmpty) {
      throw ArgumentError(
        'A valid entry, idempotency key, source, and reversal reason are required.',
      );
    }
    final db = await _databaseProvider();
    db.execute('BEGIN IMMEDIATE');
    try {
      final repeated = db.select(
        'SELECT id, reverses_entry_id, source, note FROM settlement_entries '
        'WHERE idempotency_key = ?',
        [idempotencyKey],
      );
      if (repeated.isNotEmpty) {
        if (repeated.single['reverses_entry_id'] != entryId ||
            repeated.single['source'] != source ||
            repeated.single['note'] != reason) {
          throw StateError(
            'Idempotency key was reused for a different reversal.',
          );
        }
        db.execute('COMMIT');
        return;
      }
      final rows = db.select(
        '''
        SELECT e.* FROM settlement_entries e
        LEFT JOIN settlement_entries r ON r.reverses_entry_id = e.id
        WHERE e.id = ? AND e.effect = 1 AND r.id IS NULL
        ''',
        [entryId],
      );
      if (rows.isEmpty) {
        throw StateError('Entry does not exist or has already been reversed.');
      }
      final entry = rows.single;
      final partyType = entry['party_type'] as String;
      final partyId = entry['party_id'] as int;
      final missionId = entry['mission_id'] as int;
      final reversalId = _insertEntry(
        db,
        partyType: partyType,
        partyId: partyId,
        missionId: missionId,
        entryKind: entry['entry_kind'] as String,
        amount: (entry['amount'] as num).toDouble(),
        currencyCode: entry['currency_code'] as String,
        effect: -1,
        dueDate: entry['due_date'] == null
            ? null
            : DateTime.parse(entry['due_date'] as String),
        source: source,
        note: reason,
        idempotencyKey: idempotencyKey,
        reversesEntryId: entryId,
      );
      _insertAudit(
        db,
        eventType: 'entry_reversed',
        entryId: reversalId,
        source: source,
        note: reason,
      );
      _rebalance(
        db,
        partyType: partyType,
        partyId: partyId,
        missionId: missionId,
        currencyCode: entry['currency_code'] as String,
      );
      db.execute('COMMIT');
    } catch (error, stackTrace) {
      _rollback(db, error, stackTrace);
    }
  }

  void _validateEntry({
    required String partyType,
    required int partyId,
    required int missionId,
    required String entryKind,
    required double amount,
    required String currencyCode,
    required DateTime? dueDate,
    required String idempotencyKey,
    required String source,
  }) {
    if (!{'worker', 'transporter'}.contains(partyType) ||
        !{'obligation', 'payment'}.contains(entryKind) ||
        partyId <= 0 ||
        missionId <= 0 ||
        !amount.isFinite ||
        amount <= 0 ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(currencyCode) ||
        idempotencyKey.trim().isEmpty ||
        source.trim().isEmpty ||
        (entryKind == 'obligation' && dueDate == null) ||
        (entryKind == 'payment' && dueDate != null)) {
      throw ArgumentError('Invalid financial settlement entry.');
    }
  }

  void _verifySameRequest(
    Map<String, Object?> row, {
    required String partyType,
    required int partyId,
    required int missionId,
    required String entryKind,
    required double amount,
    required String currencyCode,
    required DateTime? dueDate,
    required String source,
    required String? note,
  }) {
    if (row['party_type'] != partyType ||
        row['party_id'] != partyId ||
        row['mission_id'] != missionId ||
        row['entry_kind'] != entryKind ||
        ((row['amount'] as num).toDouble() - amount).abs() > _epsilon ||
        row['currency_code'] != currencyCode ||
        row['due_date'] != (dueDate == null ? null : _dateOnly(dueDate)) ||
        row['source'] != source ||
        row['note'] != note) {
      throw StateError('Idempotency key was reused with a different entry.');
    }
  }

  void _validateAccountExists(
    Database db,
    String partyType,
    int partyId,
    int missionId,
  ) {
    final table = partyType == 'worker' ? 'workers' : 'transporters';
    if (db.select('SELECT id FROM $table WHERE id = ? AND is_deleted = 0', [
      partyId,
    ]).isEmpty) {
      throw StateError('The selected party does not exist or is inactive.');
    }
    if (db.select('SELECT id FROM missions WHERE id = ? AND is_deleted = 0', [
      missionId,
    ]).isEmpty) {
      throw StateError('The selected campaign does not exist or is inactive.');
    }
  }

  int _insertEntry(
    Database db, {
    required String partyType,
    required int partyId,
    required int missionId,
    required String entryKind,
    required double amount,
    required String currencyCode,
    required int effect,
    required DateTime? dueDate,
    required String source,
    required String? note,
    required String idempotencyKey,
    int? reversesEntryId,
  }) {
    final now = DateTime.now().toLocal().toIso8601String();
    db.execute(
      '''
      INSERT INTO settlement_entries (
        party_type, party_id, mission_id, entry_kind, amount, currency_code, effect,
        due_date, source, note, idempotency_key, reverses_entry_id, created_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        partyType,
        partyId,
        missionId,
        entryKind,
        amount,
        currencyCode,
        effect,
        dueDate == null ? null : _dateOnly(dueDate),
        source,
        note,
        idempotencyKey,
        reversesEntryId,
        now,
      ],
    );
    return db.lastInsertRowId;
  }

  void _rebalance(
    Database db, {
    required String partyType,
    required int partyId,
    required int missionId,
    required String currencyCode,
  }) {
    final entries = db.select(
      '''
      SELECT e.*
      FROM settlement_entries e
      LEFT JOIN settlement_entries r ON r.reverses_entry_id = e.id
      WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = ?
        AND e.currency_code = ? AND e.effect = 1 AND r.id IS NULL
      ''',
      [partyType, partyId, missionId, currencyCode],
    );
    final obligations =
        entries.where((row) => row['entry_kind'] == 'obligation').toList()
          ..sort((a, b) {
            final dateOrder = (a['due_date'] as String).compareTo(
              b['due_date'] as String,
            );
            if (dateOrder != 0) return dateOrder;
            final createdOrder = (a['created_at'] as String).compareTo(
              b['created_at'] as String,
            );
            return createdOrder != 0
                ? createdOrder
                : (a['id'] as int).compareTo(b['id'] as int);
          });
    final payments =
        entries.where((row) => row['entry_kind'] == 'payment').toList()
          ..sort((a, b) {
            final createdOrder = (a['created_at'] as String).compareTo(
              b['created_at'] as String,
            );
            return createdOrder != 0
                ? createdOrder
                : (a['id'] as int).compareTo(b['id'] as int);
          });

    final desired = <(int, int), double>{};
    final obligationAllocated = <int, double>{};
    for (final payment in payments) {
      var available = (payment['amount'] as num).toDouble();
      for (final obligation in obligations) {
        final obligationId = obligation['id'] as int;
        final outstanding =
            (obligation['amount'] as num).toDouble() -
            (obligationAllocated[obligationId] ?? 0.0);
        if (outstanding <= _epsilon) continue;
        final allocated = available < outstanding ? available : outstanding;
        if (allocated <= _epsilon) break;
        final key = (payment['id'] as int, obligationId);
        desired[key] = allocated;
        obligationAllocated[obligationId] =
            (obligationAllocated[obligationId] ?? 0.0) + allocated;
        available -= allocated;
      }
    }

    final existingRows = db.select(
      '''
      SELECT allocation.payment_entry_id, allocation.obligation_entry_id,
        SUM(CASE WHEN allocation.event_type = 'allocation'
          THEN allocation.amount ELSE -allocation.amount END)
          AS amount
      FROM settlement_allocation_events allocation
      JOIN settlement_entries payment ON payment.id = allocation.payment_entry_id
      JOIN settlement_entries obligation ON obligation.id = allocation.obligation_entry_id
      WHERE payment.party_type = ? AND payment.party_id = ?
        AND payment.mission_id = ? AND payment.currency_code = ?
        AND obligation.currency_code = payment.currency_code
      GROUP BY allocation.payment_entry_id, allocation.obligation_entry_id
      ''',
      [partyType, partyId, missionId, currencyCode],
    );
    final current = <(int, int), double>{
      for (final row in existingRows)
        (row['payment_entry_id'] as int, row['obligation_entry_id'] as int):
            (row['amount'] as num).toDouble(),
    };
    final pairs = {...current.keys, ...desired.keys};
    final now = DateTime.now().toLocal().toIso8601String();
    for (final pair in pairs) {
      final currentAmount = current[pair] ?? 0.0;
      final desiredAmount = desired[pair] ?? 0.0;
      if ((currentAmount - desiredAmount).abs() <= _epsilon) continue;
      if (currentAmount < -_epsilon) {
        throw StateError('Settlement allocations are inconsistent.');
      }
      if (currentAmount > _epsilon) {
        final allocations = db.select(
          '''
          SELECT a.id, a.amount,
            COALESCE((
              SELECT SUM(r.amount) FROM settlement_allocation_events r
              WHERE r.event_type = 'reversal' AND r.reverses_event_id = a.id
            ), 0) AS reversed
          FROM settlement_allocation_events a
          WHERE a.event_type = 'allocation'
            AND a.payment_entry_id = ? AND a.obligation_entry_id = ?
          ''',
          [pair.$1, pair.$2],
        );
        var remainingToReverse = currentAmount;
        for (final allocation in allocations) {
          final available =
              (allocation['amount'] as num).toDouble() -
              (allocation['reversed'] as num).toDouble();
          if (available <= _epsilon) continue;
          final reversalAmount = available < remainingToReverse
              ? available
              : remainingToReverse;
          db.execute(
            '''
            INSERT INTO settlement_allocation_events (
              payment_entry_id, obligation_entry_id, amount, event_type,
              reverses_event_id, created_at
            ) VALUES (?, ?, ?, 'reversal', ?, ?)
            ''',
            [pair.$1, pair.$2, reversalAmount, allocation['id'], now],
          );
          final eventId = db.lastInsertRowId;
          _insertAudit(
            db,
            eventType: 'allocation_reversed',
            allocationEventId: eventId,
            source: 'automatic_fifo',
            note: 'Rebalanced FIFO allocation.',
          );
          remainingToReverse -= reversalAmount;
          if (remainingToReverse <= _epsilon) break;
        }
      }
      if (desiredAmount > _epsilon) {
        db.execute(
          '''
          INSERT INTO settlement_allocation_events (
            payment_entry_id, obligation_entry_id, amount, event_type,
            reverses_event_id, created_at
          ) VALUES (?, ?, ?, 'allocation', NULL, ?)
          ''',
          [pair.$1, pair.$2, desiredAmount, now],
        );
        final eventId = db.lastInsertRowId;
        _insertAudit(
          db,
          eventType: 'allocation_created',
          allocationEventId: eventId,
          source: 'automatic_fifo',
          note: null,
        );
      }
    }
  }

  void _insertAudit(
    Database db, {
    required String eventType,
    int? entryId,
    int? allocationEventId,
    int? historyReviewId,
    required String source,
    String? note,
  }) {
    db.execute(
      '''
      INSERT INTO settlement_audit_events (
        event_type, entry_id, allocation_event_id, history_review_id,
        source, note, created_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        eventType,
        entryId,
        allocationEventId,
        historyReviewId,
        source,
        note,
        DateTime.now().toLocal().toIso8601String(),
      ],
    );
  }

  Never _rollback(Database db, Object error, StackTrace stackTrace) {
    try {
      db.execute('ROLLBACK');
    } catch (rollbackError) {
      Error.throwWithStackTrace(
        StateError(
          'Settlement operation failed ($error); '
          'rollback failed ($rollbackError).',
        ),
        stackTrace,
      );
    }
    Error.throwWithStackTrace(error, stackTrace);
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
