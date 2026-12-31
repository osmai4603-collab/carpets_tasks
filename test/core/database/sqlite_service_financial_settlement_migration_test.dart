import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  for (final version in [16, 17]) {
    test(
      'v$version settlement migration preserves historical transactions',
      () {
        final db = sqlite3.openInMemory();
        addTearDown(db.close);
        db.userVersion = version;
        db.execute('''
        CREATE TABLE missions (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
        db.execute(
          "INSERT INTO missions (id, title) VALUES (7, 'Historical campaign')",
        );
        db.execute('''
        CREATE TABLE worker_transactions (
          id INTEGER PRIMARY KEY,
          worker_id INTEGER NOT NULL,
          mission_id INTEGER NOT NULL,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          description TEXT
        )
      ''');
        db.execute('''
        CREATE TABLE transporter_transactions (
          id INTEGER PRIMARY KEY,
          transporter_id INTEGER NOT NULL,
          mission_id INTEGER NOT NULL,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          description TEXT
        )
      ''');
        db.execute('''
        INSERT INTO worker_transactions
          (id, worker_id, mission_id, type, amount, description)
        VALUES (11, 3, 7, 'advance', 125, 'legacy worker advance')
      ''');
        db.execute('''
        INSERT INTO transporter_transactions
          (id, transporter_id, mission_id, type, amount, description)
        VALUES (21, 5, 7, 'payment', 90, 'legacy transporter payment')
      ''');

        SqliteService.migrateFinancialSettlement(db);
        SqliteService.migrateFinancialSettlement(db);

        expect(db.userVersion, version);
        final worker = db
            .select(
              'SELECT id, type, amount, description FROM worker_transactions',
            )
            .single;
        expect(worker['id'], 11);
        expect(worker['type'], 'advance');
        expect(worker['amount'], 125);
        expect(worker['description'], 'legacy worker advance');
        final transporter = db
            .select(
              'SELECT id, type, amount, description '
              'FROM transporter_transactions',
            )
            .single;
        expect(transporter['id'], 21);
        expect(transporter['type'], 'payment');
        expect(transporter['amount'], 90);
        expect(transporter['description'], 'legacy transporter payment');
        expect(
          db.select('SELECT * FROM settlement_entries'),
          isEmpty,
          reason: 'Legacy records must not gain inferred ledger entries.',
        );
        expect(
          db.select('SELECT * FROM settlement_allocation_events'),
          isEmpty,
        );
        expect(db.select('SELECT * FROM settlement_audit_events'), isEmpty);
        expect(db.select('SELECT * FROM settlement_history_reviews'), isEmpty);
      },
    );
  }
}
