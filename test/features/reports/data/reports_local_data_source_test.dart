import 'package:carpets_tasks/features/reports/data/reports_local_data_source.dart';
import 'package:carpets_tasks/features/reports/domain/report_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database database;
  late ReportsLocalDataSource dataSource;

  setUp(() {
    database = sqlite3.openInMemory();
    _createSchema(database);
    _seedDatabase(database);
    dataSource = ReportsLocalDataSource(() async => database);
  });

  tearDown(() => database.dispose());

  test(
    'campaign and cost reports preserve source currency and calculations',
    () async {
      final campaign = await dataSource.generate(
        type: ReportType.campaign,
        campaignId: 1,
      );
      expect(campaign.sections['campaign']!.single['currencyCode'], 'YER');
      expect(campaign.sections['campaign']!.single['budget'], 1000);
      expect(campaign.sections['contributions']!.single['amount'], 25);
      expect(campaign.sections['contributions']!.single['currencyCode'], 'USD');

      final costs = await dataSource.generate(
        type: ReportType.costs,
        campaignId: 1,
      );
      expect(costs.sections['estimates']!.single['estimatedTotal'], 51);
      expect(costs.sections['estimates']!.single['currencyCode'], 'USD');
      expect(costs.sections['purchases'], hasLength(2));
      expect(
        costs.sections['purchaseTotals']!
            .map((row) => (row['currencyCode'], row['total']))
            .toSet(),
        {('USD', 12.5), ('YER', 400)},
      );
    },
  );

  test('worker and transporter statements aggregate by currency', () async {
    final worker = await dataSource.generate(
      type: ReportType.workerStatement,
      campaignId: 1,
      partyId: 1,
    );
    final workerBalance = worker.sections['balances']!.single;
    expect(workerBalance['currencyCode'], 'USD');
    expect(workerBalance['due'], 100);
    expect(workerBalance['paid'], 25);
    expect(workerBalance['remaining'], 75);
    expect(workerBalance['unallocated'], 35);
    expect(workerBalance['overdue'], 75);

    final transporter = await dataSource.generate(
      type: ReportType.transporterStatement,
      campaignId: 1,
      partyId: 1,
    );
    expect(transporter.sections['account']!.single['partyName'], 'Carrier');
    expect(transporter.sections['balances']!.single['currencyCode'], 'SAR');
    expect(transporter.sections['balances']!.single['due'], 200);
  });

  test(
    'mosque report excludes deleted tasks and counts persisted statuses',
    () async {
      final report = await dataSource.generate(
        type: ReportType.mosqueStatus,
        campaignId: 1,
      );

      expect(report.sections['mosques'], hasLength(2));
      expect(
        report.sections['taskStatuses']!
            .map((row) => (row['taskStatus'], row['count']))
            .toSet(),
        {('completed', 1), ('pending', 1)},
      );
    },
  );

  test('rejects inactive campaigns and parties', () async {
    await expectLater(
      dataSource.generate(type: ReportType.campaign, campaignId: 2),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      dataSource.generate(
        type: ReportType.workerStatement,
        campaignId: 1,
        partyId: 99,
      ),
      throwsA(isA<StateError>()),
    );
  });
}

void _createSchema(Database database) {
  database.execute('''
    CREATE TABLE missions (
      id INTEGER PRIMARY KEY, title TEXT, status TEXT, total_budget REAL,
      received_amount REAL, currency_code TEXT, start_date TEXT, end_date TEXT,
      is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE donors (id INTEGER PRIMARY KEY, name TEXT, is_deleted INTEGER)
  ''');
  database.execute('''
    CREATE TABLE mission_donors (
      id INTEGER PRIMARY KEY, mission_id INTEGER, donor_id INTEGER,
      contribution_amount REAL, currency_code TEXT, created_at TEXT,
      is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE cost_estimates (
      id INTEGER PRIMARY KEY, mission_id INTEGER, carpet_price_per_meter REAL,
      insulation_price_per_meter REAL, glue_price_per_unit REAL,
      installation_price_per_meter REAL, transport_cost REAL,
      worker_transport_cost REAL, currency_code TEXT, notes TEXT,
      created_at TEXT, is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE mission_tasks (
      id INTEGER PRIMARY KEY, mission_id INTEGER, mosque_id INTEGER,
      task_number INTEGER, task_status TEXT, priority TEXT, carpet_area REAL,
      insulation_area REAL, glue_count INTEGER, delivered_carpet_area REAL,
      delivered_insulation_area REAL, delivered_glue_count INTEGER,
      due_date TEXT, is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE purchases (
      id INTEGER PRIMARY KEY, mission_id INTEGER, material_type TEXT,
      quantity REAL, unit_price REAL, total_price REAL, currency_code TEXT,
      supplier_name TEXT, purchase_date TEXT, is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE workers (id INTEGER PRIMARY KEY, name TEXT, is_deleted INTEGER)
  ''');
  database.execute('''
    CREATE TABLE transporters (
      id INTEGER PRIMARY KEY, name TEXT, is_deleted INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE settlement_entries (
      id INTEGER PRIMARY KEY, entry_kind TEXT, amount REAL, currency_code TEXT,
      effect INTEGER, due_date TEXT, source TEXT, note TEXT, created_at TEXT,
      party_type TEXT, party_id INTEGER, mission_id INTEGER,
      reverses_entry_id INTEGER
    )
  ''');
  database.execute('''
    CREATE TABLE settlement_allocation_events (
      id INTEGER PRIMARY KEY, payment_entry_id INTEGER,
      obligation_entry_id INTEGER, amount REAL, event_type TEXT
    )
  ''');
  database.execute('''
    CREATE TABLE mosques (id INTEGER PRIMARY KEY, name TEXT)
  ''');
}

void _seedDatabase(Database database) {
  database.execute('''
    INSERT INTO missions VALUES
      (1, 'Campaign A', 'approved', 1000, 500, 'YER', '2026-01-01',
       '2026-12-31', 0),
      (2, 'Deleted Campaign', 'completed', 50, 50, 'YER', NULL, NULL, 1)
  ''');
  database.execute("INSERT INTO donors VALUES (1, 'Donor A', 0)");
  database.execute('''
    INSERT INTO mission_donors VALUES
      (1, 1, 1, 25, 'USD', '2026-02-01T10:00:00', 0)
  ''');
  database.execute('''
    INSERT INTO cost_estimates VALUES
      (1, 1, 10, 4, 5, 2, 3, 7, 'USD', 'Estimate', '2026-02-01', 0)
  ''');
  database.execute("INSERT INTO mosques VALUES (1, 'Mosque A')");
  database.execute('''
    INSERT INTO mission_tasks VALUES
      (1, 1, 1, 1, 'completed', 'normal', 2, 3, 1, 1, 2, 0, NULL, 0),
      (2, 1, 1, 2, 'pending', 'important', 0, 0, 0, 0, 0, 0, NULL, 0),
      (3, 1, 1, 3, 'canceled', 'normal', 100, 100, 100, 0, 0, 0, NULL, 1)
  ''');
  database.execute('''
    INSERT INTO purchases VALUES
      (1, 1, 'carpet', 1, 12.5, 12.5, 'USD', 'Supplier A', '2026-02-02', 0),
      (2, 1, 'glue', 1, 400, 400, 'YER', 'Supplier B', '2026-02-03', 0)
  ''');
  database.execute("INSERT INTO workers VALUES (1, 'Worker', 0)");
  database.execute("INSERT INTO transporters VALUES (1, 'Carrier', 0)");
  database.execute('''
    INSERT INTO settlement_entries VALUES
      (1, 'obligation', 100, 'USD', 1, '2000-01-01', 'test', NULL,
       '2026-01-01', 'worker', 1, 1, NULL),
      (2, 'payment', 60, 'USD', 1, NULL, 'test', NULL,
       '2026-01-02', 'worker', 1, 1, NULL),
      (3, 'obligation', 200, 'SAR', 1, '2099-01-01', 'test', NULL,
       '2026-01-03', 'transporter', 1, 1, NULL)
  ''');
  database.execute('''
    INSERT INTO settlement_allocation_events VALUES
      (1, 2, 1, 30, 'allocation'),
      (2, 2, 1, 5, 'reversal')
  ''');
}
