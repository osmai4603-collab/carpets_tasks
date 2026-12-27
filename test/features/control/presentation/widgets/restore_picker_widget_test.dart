import 'package:carpets_tasks/features/control/presentation/widgets/restore_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the restore action and file picker hint', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RestorePickerWidget())),
    );

    expect(find.text('استعادة البيانات'), findsOneWidget);
    expect(find.text('اختر ملف نسخة احتياطية صالحًا'), findsOneWidget);
  });
}
