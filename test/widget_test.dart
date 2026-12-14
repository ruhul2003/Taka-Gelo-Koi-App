import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taka_gelo_koi/core/theme/app_theme.dart';
import 'package:taka_gelo_koi/data/local_storage_service.dart';
import 'package:taka_gelo_koi/main.dart';
import 'package:taka_gelo_koi/models/app_settings.dart';
import 'package:taka_gelo_koi/models/finance_mode.dart';
import 'package:taka_gelo_koi/screens/ledger_screen.dart';
import 'package:taka_gelo_koi/state/finance_controller.dart';
import 'package:taka_gelo_koi/widgets/ocean_glass_backdrop.dart';

void main() {
  testWidgets(
      'renders light theme, sidebar, dashboard mode tabs, and adds entry',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();
    await controller.completeAuth(name: 'Guest User');

    expect(controller.settings.themeChoice, AppThemeChoice.light);

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.textContaining('Guest User'), findsOneWidget);
    expect(find.text('Taka Gelo Koi'), findsNothing);
    expect(find.textContaining('৳'), findsWidgets);

    // Language & theme toggles are in the sidebar, not the top bar
    expect(find.text('EN'), findsNothing);
    // Dashboard keeps only Daily pill; Business & Study are in the sidebar
    expect(find.text('Daily'), findsNothing); // Bengali default before switching to English
    expect(find.text('Business'), findsNothing);
    expect(find.text('Study'), findsNothing);

    // Open sidebar drawer, switch language to English and switch to Study mode
    await tester.tap(find.byIcon(Icons.menu_rounded).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Switch to English'),
      100,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Switch to English'));
    await tester.pumpAndSettle();
    expect(find.text('FINANCE MODE'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Student Budget Mode'),
      -100,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Student Budget Mode'));
    await tester.pumpAndSettle();
    expect(controller.activeMode, FinanceMode.study);
    expect(find.textContaining('Current Balance'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Daily'), findsNothing);
    expect(find.text('Business'), findsNothing);

    // Tapping the Change button opens mode picker to switch modes
    await tester.tap(find.byKey(const ValueKey('change_mode_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily').last);
    await tester.pumpAndSettle();
    expect(controller.activeMode, FinanceMode.daily);
    expect(find.text('Daily'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('change_mode_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business').last);
    await tester.pumpAndSettle();
    expect(controller.activeMode, FinanceMode.business);
    expect(find.text('Business'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('change_mode_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study').last);
    await tester.pumpAndSettle();
    expect(controller.activeMode, FinanceMode.study);
    expect(find.text('Study'), findsOneWidget);

    // Tap top-right notification icon to open Alerts sheet
    await tester.tap(find.byTooltip('Alerts').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Alerts'), findsWidgets);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    // Open Quick Entry sheet and add an expense
    await tester.tap(find.byKey(const ValueKey('quick_entry_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '500');
    await tester.enterText(find.byType(TextFormField).at(1), 'Lab Notebook');
    await tester.ensureVisible(find.textContaining('Save Entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Save Entry'));
    await tester.pumpAndSettle();

    // Open Ledger tab and verify the saved entry appears there
    await tester.tap(find.byIcon(Icons.bar_chart_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Lab Notebook'), findsOneWidget);

    // Return to Home tab and verify 3x3 quick-action grid + Savings Goals
    await tester.tap(find.byIcon(Icons.home_rounded).last);
    await tester.pumpAndSettle();
    expect(find.text('Ledger'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Savings Goals'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Savings Goals'));
    await tester.pumpAndSettle();
    expect(find.text('New Goal'), findsOneWidget);
  });

  testWidgets('edits display name in Settings without assertion errors',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();
    await controller.completeAuth(name: 'Guest User');

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Settings tab from bottom navigation dock
    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();

    // Tap profile card to edit name
    await tester.tap(find.text('Guest User'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Ruhul Amin');
    await tester.tap(find.text('নিশ্চিত করুন'));
    await tester.pumpAndSettle();

    expect(controller.settings.userName, 'Ruhul Amin');
    expect(find.text('Ruhul Amin'), findsWidgets);
  });

  testWidgets('toggles light and dark theme across all pages',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();
    await controller.completeAuth(name: 'Guest User');
    await controller.setLanguage(AppLanguage.en);

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    // Ledger starts in Light theme with light glassmorphism backdrop
    await tester.tap(find.byIcon(Icons.bar_chart_rounded).last);
    await tester.pumpAndSettle();
    final ledgerLightBg = tester.widget<Container>(
      find
          .descendant(
            of: find.descendant(
              of: find.byType(LedgerScreen),
              matching: find.byType(OceanGlassBackdrop),
            ),
            matching: find.byType(Container),
          )
          .first,
    );
    final lightGradient =
        (ledgerLightBg.decoration! as BoxDecoration).gradient! as LinearGradient;
    expect(lightGradient.colors.first, AppColors.lightGlassStart);

    // Open drawer and toggle to Dark theme
    await tester.tap(find.byIcon(Icons.menu_rounded).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Theme Mode'),
      100,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Theme Mode'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeChoice, AppThemeChoice.dark);

    // Close drawer and verify Ledger updated to Dark glassmorphism backdrop
    await tester.tapAt(const Offset(360, 300));
    await tester.pumpAndSettle();
    final ledgerDarkBg = tester.widget<Container>(
      find
          .descendant(
            of: find.descendant(
              of: find.byType(LedgerScreen),
              matching: find.byType(OceanGlassBackdrop),
            ),
            matching: find.byType(Container),
          )
          .first,
    );
    final darkGradient =
        (ledgerDarkBg.decoration! as BoxDecoration).gradient! as LinearGradient;
    expect(darkGradient.colors.first, AppColors.darkGlassStart);

    // Visit Analytics, Settings, Dues & Goals, and Home under Dark theme
    await tester.tap(find.byIcon(Icons.analytics_outlined).last);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Analytics').first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byIcon(Icons.home_rounded).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dues & Loans'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Dues & Loans'));
    await tester.pumpAndSettle();
    expect(find.text('Add Due'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Add Due').first)).brightness,
      Brightness.dark,
    );
  });

  testWidgets('renders glassmorphism Sign Up page, toggles Sign In & enters app',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final controller = FinanceController(storage);
    await controller.init();
    await controller.setLanguage(AppLanguage.en);

    expect(controller.settings.isSignedIn, isFalse);

    await tester.pumpWidget(TakaGeloKoiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign up to get started'), findsOneWidget);
    expect(find.text('OR CONTINUE WITH'), findsOneWidget);

    // Toggle to Sign In mode and back to Sign Up mode
    await tester.ensureVisible(find.text('Already have an account? Sign In'));
    await tester.tap(find.text('Already have an account? Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.ensureVisible(find.text("Don't have an account? Sign Up"));
    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);

    // Toggle Dark mode from top-right moon button on AuthScreen
    await tester.ensureVisible(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(controller.settings.themeChoice, AppThemeChoice.dark);

    // Fill Sign Up fields and submit
    await tester.enterText(find.byType(TextField).at(0), 'Ruhul Amin');
    await tester.enterText(find.byType(TextField).at(1), 'ruhul@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'secret123');
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(controller.settings.isSignedIn, isTrue);
    expect(controller.settings.userName, 'Ruhul Amin');
    expect(find.textContaining('Ruhul Amin'), findsOneWidget);

    // Open Checklist from Home grid and add an item
    await tester.scrollUntilVisible(
      find.text('Checklist'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Add Item'), findsOneWidget);

    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Buy Pens');
    await tester.enterText(find.byType(TextFormField).at(1), '120');
    await tester.tap(find.text('Save Entry'));
    await tester.pumpAndSettle();
    expect(find.text('Buy Pens'), findsOneWidget);
  });
}
