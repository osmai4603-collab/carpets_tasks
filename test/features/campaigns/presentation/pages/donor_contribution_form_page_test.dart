import 'dart:async';

import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/donor_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_donor_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/repositories/campaigns_repository.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/donor_contribution_form_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ignores stale contribution loads after changing campaign', (
    tester,
  ) async {
    final repository = _CampaignsRepositoryFake();
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => DonorContributionFormPage(
                      donor: _donor,
                      missions: [_mission(1), _mission(2)],
                      repository: repository,
                    ),
                  ),
                );
              },
              child: const Text('Open contribution form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open contribution form'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.pendingLoads.keys, containsAll([1]));

    expect(find.text('Campaign 1'), findsOneWidget);
    await tester.tap(find.text('Campaign 1'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Campaign 2').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.pendingLoads.keys, containsAll([1, 2]));

    repository.completeLoad(2, [_contribution(id: 22, missionId: 2)]);
    await tester.pump();
    expect(find.byType(TextFormField).first, findsOneWidget);
    expect(
      (tester
              .widget<TextFormField>(find.byType(TextFormField).first)
              .controller!)
          .text,
      '20',
    );

    repository.completeLoad(1, [_contribution(id: 11, missionId: 1)]);
    await tester.pump();
    expect(
      (tester
              .widget<TextFormField>(find.byType(TextFormField).first)
              .controller!)
          .text,
      '20',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repository.savedContribution?.id, 22);
    expect(repository.savedContribution?.missionId, 2);
    expect(repository.savedContribution?.contributionAmount, 20);
    expect(result, isTrue);
  });
}

final _donor = DonorEntity(
  id: 3,
  name: 'Test donor',
  phone: '12345',
  createdAt: '2026-01-01',
  updatedAt: '2026-01-01',
  isDeleted: false,
);

MissionEntity _mission(int id) => MissionEntity(
  id: id,
  title: 'Campaign $id',
  status: MissionStatusEnum.values.first,
  installationPricePerMeter: 0,
  currencyCode: 'YER',
  createdAt: '2026-01-01',
  updatedAt: '2026-01-01',
  isDeleted: false,
);

MissionDonorEntity _contribution({required int id, required int missionId}) =>
    MissionDonorEntity(
      id: id,
      missionId: missionId,
      donorId: _donor.id,
      contributionAmount: missionId * 10,
      currencyCode: 'YER',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
      isDeleted: false,
    );

class _CampaignsRepositoryFake implements CampaignsRepository {
  final Map<int, Completer<Either<Failure, List<MissionDonorEntity>>>>
  pendingLoads = {};
  MissionDonorEntity? savedContribution;

  @override
  Future<Either<Failure, List<MissionDonorEntity>>> getMissionDonors(
    int missionId,
  ) {
    return (pendingLoads[missionId] ??= Completer()).future;
  }

  void completeLoad(int missionId, List<MissionDonorEntity> contributions) {
    pendingLoads[missionId]!.complete(Right(contributions));
  }

  @override
  Future<Either<Failure, int>> addMissionDonor(
    MissionDonorEntity missionDonor,
  ) async {
    savedContribution = missionDonor;
    return Right(missionDonor.id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
