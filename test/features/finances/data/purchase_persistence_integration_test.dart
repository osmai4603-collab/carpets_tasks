import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/purchase_material_type.dart';
import 'package:carpets_tasks/features/finances/data/datasources/finances_local_datasource_impl.dart';
import 'package:carpets_tasks/features/finances/data/repositories/finances_repository_impl.dart';
import 'package:carpets_tasks/features/finances/domain/entities/purchase_entity.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/financial_summary_usecases.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/purchases_usecases.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/financial_summary_cubit.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/purchases_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late FinancesRepositoryImpl repository;
  late PurchasesCubit purchasesCubit;
  late FinancialSummaryCubit summaryCubit;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.finance_persistence_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await scratch.create();

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    sqliteService = SqliteService();
    await sqliteService.close();
    final db = await sqliteService.database;
    db.execute(
      "INSERT INTO missions (id, title, total_budget) "
      "VALUES (7, 'Finance test mission', 1000)",
    );

    repository = FinancesRepositoryImpl(
      FinancesLocalDataSourceImpl(sqliteService: sqliteService),
    );
    purchasesCubit = PurchasesCubit(
      getPurchasesUseCase: GetPurchasesUseCase(repository),
      addPurchaseUseCase: AddPurchaseUseCase(repository),
      updatePurchaseUseCase: UpdatePurchaseUseCase(repository),
      deletePurchaseUseCase: DeletePurchaseUseCase(repository),
    );
    summaryCubit = FinancialSummaryCubit(
      getMissionFinancialSummaryUseCase: GetMissionFinancialSummaryUseCase(
        repository,
      ),
    );
  });

  tearDown(() async {
    await purchasesCubit.close();
    await summaryCubit.close();
    await sqliteService.close();
    await scratch.delete(recursive: true);
  });

  test(
    'AC-007 every UI material type persists and reloads canonically',
    () async {
      for (final material in PurchaseMaterialType.values) {
        final purchase = PurchaseEntity(
          missionId: 7,
          materialType: material,
          quantity: 2,
          unitPrice: 10,
          totalPrice: 20,
          purchaseDate: DateTime.utc(2026, 1, 2),
        );

        final addResult = await repository.addPurchase(purchase);
        addResult.fold(
          (failure) => fail(failure.message),
          (id) => expect(id, greaterThan(0)),
        );
      }

      final reload = await repository.getPurchases(7, limit: 20);
      reload.fold((failure) => fail(failure.message), (purchases) {
        expect(purchases, hasLength(3));
        expect(
          purchases.map((purchase) => purchase.materialType.name).toSet(),
          {'carpet', 'insulation', 'glue'},
        );
      });
    },
  );

  test(
    'AC-008 add, edit, and delete refresh list and financial summary',
    () async {
      await summaryCubit.getMissionFinancialSummary(7);
      expect(summaryCubit.state, isA<FinancialSummaryLoaded>());

      await purchasesCubit.addPurchase(
        PurchaseEntity(
          missionId: 7,
          materialType: PurchaseMaterialType.carpet,
          quantity: 2,
          unitPrice: 10,
          totalPrice: 20,
          purchaseDate: DateTime.utc(2026, 2, 1),
        ),
      );
      await summaryCubit.getMissionFinancialSummary(7);

      expect(purchasesCubit.state, isA<PurchasesLoaded>());
      final added = (purchasesCubit.state as PurchasesLoaded).purchases.single;
      expect(added.materialType, PurchaseMaterialType.carpet);
      expect(
        (summaryCubit.state as FinancialSummaryLoaded).summary.totalPurchases,
        20,
      );

      await purchasesCubit.updatePurchase(
        added.copyWith(
          materialType: PurchaseMaterialType.glue,
          quantity: 3,
          unitPrice: 15,
          totalPrice: 45,
        ),
      );
      await summaryCubit.getMissionFinancialSummary(7);

      final updated =
          (purchasesCubit.state as PurchasesLoaded).purchases.single;
      expect(updated.materialType, PurchaseMaterialType.glue);
      expect(updated.totalPrice, 45);
      expect(
        (summaryCubit.state as FinancialSummaryLoaded).summary.totalPurchases,
        45,
      );

      await purchasesCubit.deletePurchase(updated.id!, 7);
      await summaryCubit.getMissionFinancialSummary(7);

      expect((purchasesCubit.state as PurchasesLoaded).purchases, isEmpty);
      expect(
        (summaryCubit.state as FinancialSummaryLoaded).summary.totalPurchases,
        0,
      );
    },
  );
}
