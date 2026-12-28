import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('primary campaign and dashboard labels are localized', () async {
    final english = await AppLocalizations.delegate.load(const Locale('en'));
    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));

    expect(english.dashboardWelcomeBackLabel, 'Welcome back,');
    expect(
      english.fieldOperationsSupervisorTitle,
      'Field Operations Supervisor',
    );
    expect(english.activeCampaignsTitle, 'Active Field Campaigns');
    expect(
      english.noCampaignsMessage,
      'No campaigns have been registered yet.',
    );
    expect(english.viewCampaignDetailsAndTasks, 'View details and tasks →');
    expect(english.allCampaignsFilter, 'All');
    expect(
      english.campaignPeriodLabel('Jan 1', 'Jan 2'),
      'Period: Jan 1 to Jan 2',
    );
    expect(english.retryLabel, 'Retry');
    expect(english.donorMosqueCountLabel(3), 'in 3 mosques');

    expect(arabic.dashboardWelcomeBackLabel, 'أهلاً بعودتك،');
    expect(arabic.fieldOperationsSupervisorTitle, 'مشرف التنفيذ الميداني');
    expect(arabic.allCampaignsFilter, 'الكل');
    expect(arabic.retryLabel, 'إعادة المحاولة');
    expect(arabic.donorMosqueCountLabel(3), contains('مساجد'));
  });
}
