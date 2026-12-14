import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taka_gelo_koi/data/local_storage_service.dart';
import 'package:taka_gelo_koi/main.dart';
import 'package:taka_gelo_koi/models/app_settings.dart';
import 'package:taka_gelo_koi/state/finance_controller.dart';

void main() {
  testWidgets(
      'renders light theme, sidebar, dashboard mode tabs, and adds entry',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();

    expect(controller.settings.themeChoice, AppThemeChoice.light);

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.textContaining('Taka Gelo Koi'), findsOneWidget);
    expect(find.textContaining('৳'), findsWidgets);

    // Switch language to English
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Current Balance'), findsOneWidget);

    // Open and close sidebar drawer
    await tester.tap(find.byIcon(Icons.menu_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('FINANCE MODE'), findsOneWidget);
    await tester.tapAt(const Offset(750, 300));
    await tester.pumpAndSettle();

    // Verify only the active mode ('Daily') is shown with the Change button
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Business'), findsNothing);
    expect(find.text('Study'), findsNothing);

    // Switch to Study mode via the Change button
    await tester.tap(find.byKey(const ValueKey('change_mode_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study').last);
    await tester.pumpAndSettle();

    expect(find.text('Study'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Academic vs Pocket Split'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Academic vs Pocket Split'), findsOneWidget);

    // Open Quick Entry sheet and add an expense
    await tester.tap(find.byKey(const ValueKey('quick_entry_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '500');
    await tester.enterText(find.byType(TextFormField).at(1), 'Lab Notebook');
    await tester.ensureVisible(find.textContaining('Save Entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Save Entry'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Lab Notebook'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lab Notebook'), findsOneWidget);
  });
}
