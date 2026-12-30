import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/features/campaigns/data/datasources/campaigns_local_datasource_impl.dart';
import 'package:carpets_tasks/features/campaigns/data/models/donor_model.dart';
import 'package:carpets_tasks/features/campaigns/data/models/mission_donor_model.dart';
import 'package:carpets_tasks/features/campaigns/data/models/mission_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late CampaignsLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.donor_workflow_test_${DateTime.now().microsecondsSinceEpoch}',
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
    await sqliteService.database;
    dataSource = CampaignsLocalDataSourceImpl(sqliteService: sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'persists donor CRUD, one contribution per campaign, and reviewed snapshots',
    () async {
      final now = DateTime.now().toIso8601String();
      final db = await sqliteService.database;
      final donorId = await dataSource.addDonor(
        DonorModel(
          id: 0,
          name: 'Test donor',
          phone: '12345',
          notes: null,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );

      final donor = (await dataSource.getDonors()).single;
      expect(donor.id, donorId);
      expect(donor.name, 'Test donor');

      await dataSource.updateDonor(
        DonorModel(
          id: donorId,
          name: 'Updated donor',
          phone: '54321',
          notes: 'updated',
          createdAt: donor.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
          isDeleted: false,
        ),
      );
      expect((await dataSource.getDonors()).single.name, 'Updated donor');

      final missionId = await dataSource.addMission(
        MissionModel(
          id: 0,
          title: 'Test campaign',
          description: null,
          status: MissionStatusEnum.surveying,
          installationPricePerMeter: 0,
          totalBudget: 1000,
          receivedAmount: 100,
          startDate: null,
          endDate: null,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );

      final firstContributionId = await dataSource.addMissionDonor(
        MissionDonorModel(
          id: 0,
          missionId: missionId,
          donorId: donorId,
          contributionAmount: 75,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      final savedContributionId = await dataSource.addMissionDonor(
        MissionDonorModel(
          id: 0,
          missionId: missionId,
          donorId: donorId,
          contributionAmount: 80,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      expect(savedContributionId, firstContributionId);
      final contributions = await dataSource.getMissionDonors(missionId);
      expect(contributions, hasLength(1));
      expect(contributions.single.contributionAmount, 80);

      final secondDonorId = await dataSource.addDonor(
        DonorModel(
          id: 0,
          name: 'Second test donor',
          phone: '67890',
          notes: null,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      await dataSource.addMissionDonor(
        MissionDonorModel(
          id: 0,
          missionId: missionId,
          donorId: secondDonorId,
          contributionAmount: 30,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );

      final initialReport = await dataSource.getLatestDonorReconciliations();
      expect(initialReport, hasLength(1));
      expect(initialReport.single.status, 'pending');
      expect(initialReport.single.missionDonorsAmount, 110);
      expect(initialReport.single.receivedAmount, 100);
      expect(
        initialReport.single.referenceSource,
        'mission_donors.contribution_amount',
      );
      expect(initialReport.single.comparisonSource, 'missions.received_amount');
      expect(db.select('SELECT id FROM donor_reconciliations'), hasLength(1));

      await dataSource.getLatestDonorReconciliations();
      expect(db.select('SELECT id FROM donor_reconciliations'), hasLength(1));
      final donorBeforeReview = await sqliteService.query(
        table: 'donors',
        where: {'id': donorId},
      );
      final missionBeforeReview = await sqliteService.query(
        table: 'missions',
        where: {'id': missionId},
      );
      final contributionsBeforeReview = await dataSource.getMissionDonors(
        missionId,
      );
      await dataSource.markDonorReconciliationReviewed(
        initialReport.single.id,
        'Manually checked; source records retained.',
      );
      final donorAfterReview = await sqliteService.query(
        table: 'donors',
        where: {'id': donorId},
      );
      final missionAfterReview = await sqliteService.query(
        table: 'missions',
        where: {'id': missionId},
      );
      final contributionsAfterReview = await dataSource.getMissionDonors(
        missionId,
      );
      expect(donorAfterReview.single, donorBeforeReview.single);
      expect(missionAfterReview.single, missionBeforeReview.single);
      expect(contributionsAfterReview, contributionsBeforeReview);
      final reviewed =
          (await dataSource.getLatestDonorReconciliations()).single;
      expect(reviewed.status, 'reviewed');
      expect(reviewed.reviewNote, 'Manually checked; source records retained.');
      expect(
        db.select('SELECT id FROM donor_reconciliation_events'),
        hasLength(2),
      );

      await dataSource.addMissionDonor(
        MissionDonorModel(
          id: 0,
          missionId: missionId,
          donorId: donorId,
          contributionAmount: 90,
          createdAt: now,
          updatedAt: DateTime.now().toIso8601String(),
          isDeleted: false,
        ),
      );
      final changedReport =
          (await dataSource.getLatestDonorReconciliations()).single;
      expect(changedReport.id, isNot(reviewed.id));
      expect(changedReport.status, 'pending');
      expect(changedReport.missionDonorsAmount, 120);

      final persistedMission = await sqliteService.query(
        table: 'missions',
        where: {'id': missionId},
      );
      expect(persistedMission.single['received_amount'], 100);
      expect(db.select('SELECT id FROM donor_reconciliations'), hasLength(2));

      await dataSource.deleteDonor(donorId);
      expect(
        (await dataSource.getDonors()).map((savedDonor) => savedDonor.id),
        [secondDonorId],
      );
      final deletedDonor = await sqliteService.query(
        table: 'donors',
        where: {'id': donorId},
        includeDeleted: true,
      );
      expect(deletedDonor.single['is_deleted'], 1);
      expect(await dataSource.getMissionDonors(missionId), hasLength(2));

      await sqliteService.close();
      expect(
        (await dataSource.getDonors()).map((savedDonor) => savedDonor.id),
        [secondDonorId],
      );
      final reopenedContributions = await dataSource.getMissionDonors(
        missionId,
      );
      expect(reopenedContributions, hasLength(2));
      expect(
        reopenedContributions
            .singleWhere((contribution) => contribution.donorId == donorId)
            .contributionAmount,
        90,
      );
      expect(
        (await dataSource.getLatestDonorReconciliations())
            .single
            .missionDonorsAmount,
        120,
      );
    },
  );

  test(
    'distinguishes matching totals from an unrecorded campaign amount',
    () async {
      final now = DateTime.now().toIso8601String();
      await dataSource.addMission(
        MissionModel(
          id: 0,
          title: 'Matched campaign',
          description: null,
          status: MissionStatusEnum.surveying,
          installationPricePerMeter: 0,
          totalBudget: 100,
          receivedAmount: 0,
          startDate: null,
          endDate: null,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      await dataSource.addMission(
        MissionModel(
          id: 0,
          title: 'Unrecorded campaign',
          description: null,
          status: MissionStatusEnum.surveying,
          installationPricePerMeter: 0,
          totalBudget: 100,
          receivedAmount: null,
          startDate: null,
          endDate: null,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );

      final reports = await dataSource.getLatestDonorReconciliations();
      expect(reports, hasLength(2));
      expect(
        reports
            .singleWhere((record) => record.missionTitle == 'Matched campaign')
            .status,
        'matched',
      );
      final unrecorded = reports.singleWhere(
        (record) => record.missionTitle == 'Unrecorded campaign',
      );
      expect(unrecorded.status, 'pending');
      expect(unrecorded.receivedAmount, isNull);
      expect(unrecorded.missionDonorsAmount, 0);
    },
  );
}
