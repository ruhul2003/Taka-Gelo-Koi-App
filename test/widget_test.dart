import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taka_gelo_koi/data/local_storage_service.dart';
import 'package:taka_gelo_koi/main.dart';
import 'package:taka_gelo_koi/state/finance_controller.dart';

void main() {
  testWidgets('renders dashboard, switches modes, and adds entry',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.textContaining('টাকা গেল'), findsOneWidget);
    expect(find.textContaining('৳'), findsWidgets);

    // Switch language to English
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Remaining Balance'), findsOneWidget);

    // Switch to Study mode
    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    expect(find.text('Academic vs Pocket Split'), findsOneWidget);

    // Open Quick Entry sheet and add an expense
    await tester.tap(find.text('Quick Entry'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '500');
    await tester.enterText(find.byType(TextFormField).at(1), 'Lab Notebook');
    await tester.ensureVisible(find.text('Save Entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Entry'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Lab Notebook'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lab Notebook'), findsOneWidget);
  });
}
