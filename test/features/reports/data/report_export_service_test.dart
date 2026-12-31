import 'dart:io';

import 'package:carpets_tasks/features/reports/data/report_export_service.dart';
import 'package:carpets_tasks/features/reports/domain/report_snapshot.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:excel_plus/excel_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporaryDirectory;
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'report_export_test_',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          if (call.method == 'getTemporaryDirectory') {
            return temporaryDirectory.path;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    await temporaryDirectory.delete(recursive: true);
  });

  test(
    'creates readable PDF and Excel files for every report in Arabic',
    () async {
      await initializeDateFormatting('ar');
      final localization = await AppLocalizations.delegate.load(
        const Locale('ar'),
      );
      final service = ReportExportService();

      for (final type in ReportType.values) {
        final snapshot = _snapshot(type);
        final pdf = await service.createPdf(snapshot, localization, 'ar');
        final pdfBytes = await pdf.readAsBytes();
        expect(String.fromCharCodes(pdfBytes.take(5)), '%PDF-');
        expect(
          String.fromCharCodes(pdfBytes.skip(pdfBytes.length - 16)),
          contains('%%EOF'),
        );

        final workbookFile = await service.createExcel(
          snapshot,
          localization,
          'ar',
        );
        final workbook = Excel.decodeBytes(await workbookFile.readAsBytes());
        expect(workbook.tables, hasLength(1));
        expect(workbook.tables.values.single.isRTL, isTrue);

        final values = workbook.tables.values.single.rows
            .expand((row) => row)
            .map((cell) => cell?.value)
            .toList();
        final decodedCells = values
            .map((value) => value?.toString() ?? '')
            .join();
        if (type == ReportType.mosqueStatus) {
          expect(decodedCells, isNot(contains('YER')));
        } else {
          expect(decodedCells, contains('YER'));
        }
        expect(decodedCells, contains(localization.reportGeneratedAt));
        final numericValues = [
          ...values.whereType<IntCellValue>().map(
            (cell) => cell.value.toDouble(),
          ),
          ...values.whereType<DoubleCellValue>().map((cell) => cell.value),
        ];
        expect(
          numericValues,
          contains(type == ReportType.mosqueStatus ? 2.0 : 125.0),
        );
      }
    },
  );
}

ReportSnapshot _snapshot(ReportType type) {
  final sections = switch (type) {
    ReportType.campaign => {
      'campaign': [
        {
          'id': 1,
          'title': 'حملة الاختبار',
          'status': 'approved',
          'budget': 125.0,
          'received': 80.0,
          'currencyCode': 'YER',
          'startDate': '2026-01-01',
          'endDate': '2026-12-31',
        },
      ],
      'contributions': [
        {
          'donorName': 'متبرع',
          'amount': 50.0,
          'currencyCode': 'YER',
          'createdAt': '2026-02-01',
        },
      ],
    },
    ReportType.costs => {
      'estimates': [
        {
          'carpetQuantity': 2.0,
          'carpetPricePerMeter': 10.0,
          'insulationQuantity': 1.0,
          'insulationPricePerMeter': 5.0,
          'glueQuantity': 1,
          'gluePricePerUnit': 3.0,
          'installationPricePerMeter': 4.0,
          'transportCost': 5.0,
          'workerTransportCost': 6.0,
          'estimatedTotal': 125.0,
          'currencyCode': 'YER',
          'notes': 'ملاحظة',
        },
      ],
      'purchases': [
        {
          'materialType': 'carpet',
          'quantity': 1,
          'unitPrice': 125.0,
          'totalPrice': 125.0,
          'currencyCode': 'YER',
          'supplierName': 'مورد',
          'purchaseDate': '2026-02-01',
        },
      ],
      'purchaseTotals': [
        {'currencyCode': 'YER', 'total': 125.0},
      ],
    },
    ReportType.workerStatement || ReportType.transporterStatement => {
      'account': [
        {'partyName': 'طرف'},
      ],
      'ledger': [
        {
          'createdAt': '2026-02-01',
          'entryKind': 'payment',
          'amount': 125.0,
          'currencyCode': 'YER',
          'allocatedAmount': 125.0,
          'dueDate': null,
          'source': 'test',
          'note': null,
        },
      ],
      'balances': [
        {
          'currencyCode': 'YER',
          'due': 125.0,
          'paid': 125.0,
          'remaining': 0.0,
          'unallocated': 0.0,
          'overdue': 0.0,
        },
      ],
    },
    ReportType.mosqueStatus => {
      'mosques': [
        {
          'mosqueName': 'مسجد',
          'taskNumber': 1,
          'taskStatus': 'completed',
          'priority': 'normal',
          'carpetArea': 2.0,
          'insulationArea': 1.0,
          'glueCount': 1,
          'deliveredCarpetArea': 2.0,
          'deliveredInsulationArea': 1.0,
          'deliveredGlueCount': 1,
          'dueDate': '2026-12-31',
        },
      ],
      'taskStatuses': [
        {'taskStatus': 'completed', 'count': 1},
      ],
    },
  };
  return ReportSnapshot(
    type: type,
    campaignName: 'حملة الاختبار',
    generatedAt: DateTime(2026, 2, 3, 10, 30),
    sections: sections,
  );
}
