import 'package:carpets_tasks/features/control/presentation/pages/dashboard_page.dart'
    as control;
import 'package:carpets_tasks/features/execution/presentation/pages/dashboard_page.dart'
    as execution;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBuildContext extends Mock implements BuildContext {}

void main() {
  test(
    'legacy dashboard entry delegates to the canonical navigation shell',
    () {
      final page = const control.DashboardPage().build(MockBuildContext());

      expect(page, isA<execution.DashboardPage>());
    },
  );
}
