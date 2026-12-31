import 'package:sqlite3/sqlite3.dart';

import '../../campaigns/domain/entities/cost_estimate_breakdown.dart';
import '../../campaigns/domain/entities/cost_estimate_entity.dart';
import '../../campaigns/domain/entities/cost_estimate_quantities.dart';
import '../domain/report_snapshot.dart';

class ReportsLocalDataSource {
  final Future<Database> Function() _getDatabase;

  const ReportsLocalDataSource(this._getDatabase);

  Future<List<ReportOption>> getCampaigns() async {
    final db = await _getDatabase();
    return db
        .select(
          'SELECT id, title, currency_code FROM missions '
          'WHERE is_deleted = 0 ORDER BY title COLLATE NOCASE',
        )
        .map(
          (row) => ReportOption(
            id: row['id'] as int,
            name: row['title'] as String,
            currencyCode: row['currency_code'] as String? ?? 'YER',
          ),
        )
        .toList();
  }

  Future<List<ReportOption>> getParties(String partyType) async {
    final table = switch (partyType) {
      'worker' => 'workers',
      'transporter' => 'transporters',
      _ => throw ArgumentError.value(partyType, 'partyType'),
    };
    final db = await _getDatabase();
    return db
        .select(
          'SELECT id, name FROM $table '
          'WHERE is_deleted = 0 ORDER BY name COLLATE NOCASE',
        )
        .map(
          (row) =>
              ReportOption(id: row['id'] as int, name: row['name'] as String),
        )
        .toList();
  }

  Future<ReportSnapshot> generate({
    required ReportType type,
    required int campaignId,
    int? partyId,
  }) async {
    final db = await _getDatabase();
    final campaignRows = db.select(
      'SELECT id, title FROM missions WHERE id = ? AND is_deleted = 0',
      [campaignId],
    );
    if (campaignRows.isEmpty) {
      throw StateError('The selected campaign does not exist or is inactive.');
    }
    final campaignName = campaignRows.single['title'] as String;
    final sections = switch (type) {
      ReportType.campaign => _campaignSections(db, campaignId),
      ReportType.costs => _costSections(db, campaignId),
      ReportType.workerStatement => _settlementSections(
        db,
        campaignId,
        partyId,
        'worker',
      ),
      ReportType.transporterStatement => _settlementSections(
        db,
        campaignId,
        partyId,
        'transporter',
      ),
      ReportType.mosqueStatus => _mosqueSections(db, campaignId),
    };
    return ReportSnapshot(
      type: type,
      campaignName: campaignName,
      generatedAt: DateTime.now(),
      sections: sections,
    );
  }

  Map<String, List<Map<String, Object?>>> _campaignSections(
    Database db,
    int campaignId,
  ) {
    final mission = db
        .select(
          '''
          SELECT id, title, status, total_budget, received_amount,
            currency_code, start_date, end_date
          FROM missions WHERE id = ? AND is_deleted = 0
          ''',
          [campaignId],
        )
        .single;
    final contributors = db.select(
      '''
      SELECT d.name AS donorName, md.contribution_amount AS amount,
        md.currency_code AS currencyCode, md.created_at AS createdAt
      FROM mission_donors md
      JOIN donors d ON d.id = md.donor_id
      WHERE md.mission_id = ? AND md.is_deleted = 0 AND d.is_deleted = 0
      ORDER BY md.created_at, md.id
      ''',
      [campaignId],
    );
    return {
      'campaign': [
        {
          'id': mission['id'],
          'title': mission['title'],
          'status': mission['status'],
          'budget': mission['total_budget'],
          'received': mission['received_amount'],
          'currencyCode': mission['currency_code'],
          'startDate': mission['start_date'],
          'endDate': mission['end_date'],
        },
      ],
      'contributions': contributors
          .map((row) => Map<String, Object?>.from(row))
          .toList(),
    };
  }

  Map<String, List<Map<String, Object?>>> _costSections(
    Database db,
    int campaignId,
  ) {
    final estimates = db.select(
      '''
      SELECT estimate.carpet_price_per_meter,
        estimate.insulation_price_per_meter, estimate.glue_price_per_unit,
        estimate.installation_price_per_meter, estimate.transport_cost,
        estimate.worker_transport_cost, estimate.currency_code, estimate.notes,
        estimate.created_at,
        COALESCE((SELECT SUM(carpet_area) FROM mission_tasks
          WHERE mission_id = estimate.mission_id AND is_deleted = 0), 0)
          AS carpet_quantity,
        COALESCE((SELECT SUM(insulation_area) FROM mission_tasks
          WHERE mission_id = estimate.mission_id AND is_deleted = 0), 0)
          AS insulation_quantity,
        COALESCE((SELECT SUM(glue_count) FROM mission_tasks
          WHERE mission_id = estimate.mission_id AND is_deleted = 0), 0)
          AS glue_quantity
      FROM cost_estimates estimate
      WHERE estimate.mission_id = ? AND estimate.is_deleted = 0
      ORDER BY estimate.id DESC
      ''',
      [campaignId],
    );
    final purchases = db.select(
      '''
      SELECT material_type AS materialType, quantity, unit_price AS unitPrice,
        total_price AS totalPrice, currency_code AS currencyCode,
        supplier_name AS supplierName, purchase_date AS purchaseDate
      FROM purchases
      WHERE mission_id = ? AND is_deleted = 0
      ORDER BY purchase_date, id
      ''',
      [campaignId],
    );
    final estimatesByCurrency = db.select(
      '''
      SELECT currency_code AS currencyCode, SUM(total_price) AS total
      FROM purchases
      WHERE mission_id = ? AND is_deleted = 0
      GROUP BY currency_code ORDER BY currency_code
      ''',
      [campaignId],
    );
    final estimateRows = estimates.map((row) {
      final createdAt = row['created_at'] as String;
      final estimate = CostEstimateEntity(
        id: 0,
        missionId: campaignId,
        carpetPricePerMeter: (row['carpet_price_per_meter'] as num).toDouble(),
        insulationPricePerMeter: (row['insulation_price_per_meter'] as num)
            .toDouble(),
        gluePricePerUnit: (row['glue_price_per_unit'] as num).toDouble(),
        installationPricePerMeter: (row['installation_price_per_meter'] as num)
            .toDouble(),
        transportCost: (row['transport_cost'] as num).toDouble(),
        workerTransportCost: (row['worker_transport_cost'] as num).toDouble(),
        currencyCode: row['currency_code'] as String? ?? 'YER',
        notes: row['notes'] as String?,
        createdAt: createdAt,
        updatedAt: createdAt,
        isDeleted: false,
      );
      final carpetQuantity = (row['carpet_quantity'] as num).toDouble();
      final insulationQuantity = (row['insulation_quantity'] as num).toDouble();
      final glueQuantity = (row['glue_quantity'] as num).toInt();
      final breakdown = CostEstimateBreakdown.calculate(
        estimate: estimate,
        quantities: CostEstimateQuantities(
          carpetArea: carpetQuantity,
          insulationArea: insulationQuantity,
          glueCount: glueQuantity,
        ),
      );
      return <String, Object?>{
        'carpetPricePerMeter': estimate.carpetPricePerMeter,
        'insulationPricePerMeter': estimate.insulationPricePerMeter,
        'gluePricePerUnit': estimate.gluePricePerUnit,
        'installationPricePerMeter': estimate.installationPricePerMeter,
        'transportCost': estimate.transportCost,
        'workerTransportCost': estimate.workerTransportCost,
        'currencyCode': estimate.currencyCode,
        'notes': estimate.notes,
        'createdAt': estimate.createdAt,
        'carpetQuantity': carpetQuantity,
        'insulationQuantity': insulationQuantity,
        'glueQuantity': glueQuantity,
        'estimatedTotal': breakdown.total,
      };
    }).toList();
    return {
      'estimates': estimateRows,
      'purchases': purchases
          .map((row) => Map<String, Object?>.from(row))
          .toList(),
      'purchaseTotals': estimatesByCurrency
          .map((row) => Map<String, Object?>.from(row))
          .toList(),
    };
  }

  Map<String, List<Map<String, Object?>>> _settlementSections(
    Database db,
    int campaignId,
    int? partyId,
    String partyType,
  ) {
    if (partyId == null || partyId <= 0) {
      throw ArgumentError.value(partyId, 'partyId', 'A party is required.');
    }
    final partyTable = partyType == 'worker' ? 'workers' : 'transporters';
    final partyRows = db.select(
      'SELECT id, name FROM $partyTable WHERE id = ? AND is_deleted = 0',
      [partyId],
    );
    if (partyRows.isEmpty) {
      throw StateError('The selected party does not exist or is inactive.');
    }
    final entries = db.select(
      '''
      SELECT e.id, e.entry_kind, e.amount, e.currency_code, e.effect,
        e.due_date, e.source, e.note, e.created_at,
        COALESCE((
          SELECT SUM(CASE WHEN a.event_type = 'allocation'
            THEN a.amount ELSE -a.amount END)
          FROM settlement_allocation_events a
          WHERE a.payment_entry_id = e.id OR a.obligation_entry_id = e.id
        ), 0) AS allocated_amount
      FROM settlement_entries e
      LEFT JOIN settlement_entries reversal ON reversal.reverses_entry_id = e.id
      WHERE e.party_type = ? AND e.party_id = ? AND e.mission_id = ?
        AND e.effect = 1 AND reversal.id IS NULL
      ORDER BY e.created_at, e.id
      ''',
      [partyType, partyId, campaignId],
    );
    final totals = <String, Map<String, Object?>>{};
    final today = DateTime.now();
    for (final entry in entries) {
      final currency = entry['currency_code'] as String;
      final total = totals.putIfAbsent(
        currency,
        () => {
          'currencyCode': currency,
          'due': 0.0,
          'paid': 0.0,
          'remaining': 0.0,
          'unallocated': 0.0,
          'overdue': 0.0,
        },
      );
      final amount = (entry['amount'] as num).toDouble();
      final allocated = (entry['allocated_amount'] as num).toDouble();
      if (entry['entry_kind'] == 'obligation') {
        total['due'] = (total['due'] as double) + amount;
        final outstanding = amount - allocated;
        total['remaining'] = (total['remaining'] as double) + outstanding;
        final dueDate = entry['due_date'] as String?;
        if (outstanding > 0 &&
            dueDate != null &&
            DateTime.parse(
              dueDate,
            ).isBefore(DateTime(today.year, today.month, today.day))) {
          total['overdue'] = (total['overdue'] as double) + outstanding;
        }
      } else {
        total['paid'] = (total['paid'] as double) + allocated;
        total['unallocated'] =
            (total['unallocated'] as double) + amount - allocated;
      }
    }
    return {
      'account': [
        {'partyName': partyRows.single['name']},
      ],
      'ledger': entries
          .map(
            (row) => <String, Object?>{
              'id': row['id'],
              'entryKind': row['entry_kind'],
              'amount': row['amount'],
              'currencyCode': row['currency_code'],
              'effect': row['effect'],
              'dueDate': row['due_date'],
              'source': row['source'],
              'note': row['note'],
              'createdAt': row['created_at'],
              'allocatedAmount': row['allocated_amount'],
            },
          )
          .toList(),
      'balances': totals.values.toList(),
    };
  }

  Map<String, List<Map<String, Object?>>> _mosqueSections(
    Database db,
    int campaignId,
  ) {
    final tasks = db.select(
      '''
      SELECT mosque.name AS mosqueName, task.task_number AS taskNumber,
        task.task_status AS taskStatus, task.priority,
        task.carpet_area AS carpetArea,
        task.insulation_area AS insulationArea, task.glue_count AS glueCount,
        task.delivered_carpet_area AS deliveredCarpetArea,
        task.delivered_insulation_area AS deliveredInsulationArea,
        task.delivered_glue_count AS deliveredGlueCount,
        task.due_date AS dueDate
      FROM mission_tasks task
      JOIN mosques mosque ON mosque.id = task.mosque_id
      WHERE task.mission_id = ? AND task.is_deleted = 0
      ORDER BY task.task_number, mosque.name COLLATE NOCASE
      ''',
      [campaignId],
    );
    final statusCounts = db.select(
      '''
      SELECT task_status AS taskStatus, COUNT(*) AS count
      FROM mission_tasks
      WHERE mission_id = ? AND is_deleted = 0
      GROUP BY task_status ORDER BY task_status
      ''',
      [campaignId],
    );
    return {
      'mosques': tasks.map((row) => Map<String, Object?>.from(row)).toList(),
      'taskStatuses': statusCounts
          .map((row) => Map<String, Object?>.from(row))
          .toList(),
    };
  }
}
