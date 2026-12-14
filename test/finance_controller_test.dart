import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taka_gelo_koi/core/utils/formatters.dart';
import 'package:taka_gelo_koi/data/local_storage_service.dart';
import 'package:taka_gelo_koi/models/checklist_item.dart';
import 'package:taka_gelo_koi/models/due_item.dart';
import 'package:taka_gelo_koi/models/finance_alert.dart';
import 'package:taka_gelo_koi/models/finance_mode.dart';
import 'package:taka_gelo_koi/models/savings_goal.dart';
import 'package:taka_gelo_koi/models/transaction_item.dart';
import 'package:taka_gelo_koi/services/pdf_report_service.dart';
import 'package:taka_gelo_koi/state/finance_controller.dart';

void main() {
  group('AppFormatters', () {
    test('formats numbers and currencies cleanly', () {
      expect(AppFormatters.formatNumber(15000), '15,000');
      expect(AppFormatters.formatNumber(1200.5, decimals: 2), '1,200.50');
      expect(
        AppFormatters.formatCurrency(15000, showSign: true),
        '+৳ 15,000',
      );
      expect(
        AppFormatters.formatCurrency(1200, showSign: true, isExpense: true),
        '-৳ 1,200',
      );
    });
  });

  group('FinanceController', () {
    late FinanceController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      controller = FinanceController(storage);
      await controller.init();
      controller.setPeriodFilter(TimePeriodFilter.all);
    });

    test('seeds initial demo data and computes Daily totals', () {
      expect(controller.activeMode, FinanceMode.daily);
      expect(controller.totalIncome(), 15000);
      expect(controller.totalExpense(), 11470);
      expect(controller.balance(), 3530);
      expect(controller.currentBalance(), 3530);
      expect(controller.overallCurrentBalance(), 32680);
    });

    test('adds, updates, and deletes a transaction', () async {
      final beforeCount = controller.transactionsForMode().length;
      final newItem = TransactionItem(
        id: 'tx_test_1',
        mode: FinanceMode.daily,
        type: TransactionType.expense,
        title: 'Coffee',
        amount: 250,
        categoryId: 'daily_food',
        paymentMethod: PaymentMethod.cash,
        date: DateTime.now(),
      );

      await controller.addTransaction(newItem);
      expect(controller.transactionsForMode().length, beforeCount + 1);
      expect(controller.totalExpense(), 11720);

      await controller.updateTransaction(newItem.copyWith(amount: 500));
      expect(controller.totalExpense(), 11970);

      await controller.deleteTransaction('tx_test_1');
      expect(controller.transactionsForMode().length, beforeCount);
      expect(controller.totalExpense(), 11470);
    });

    test('computes Business profit margin and filters correctly', () async {
      await controller.setActiveMode(FinanceMode.business);
      expect(controller.totalIncome(), 50500);
      expect(controller.totalExpense(), 26700);
      expect(controller.balance(), 23800);
      expect(controller.profitMarginPercent(), closeTo(47.12, 0.1));

      controller.setBusinessFilter(BusinessFilter.customerPayments);
      expect(controller.transactionsForMode().length, 1);
      expect(controller.totalIncome(), 18000);
    });

    test('computes Study academic vs pocket split', () async {
      await controller.setActiveMode(FinanceMode.study);
      final split = controller.studyExpenseSplit();
      expect(split.academic, 4450);
      expect(split.pocket, 4200);
    });

    test('exports JSON and CSV and clears data', () async {
      expect(controller.exportAsJson(), contains('Taka Gelo Koi'));
      expect(controller.exportAsCsv(), contains('id,mode,type,title'));

      await controller.clearAllData();
      expect(controller.allTransactions, isEmpty);
      expect(controller.allDues, isEmpty);
      expect(controller.allGoals, isEmpty);
    });

    test('tracks dues and settles receivable into ledger', () async {
      final beforeIncome = controller.totalIncome(FinanceMode.daily);
      final due = DueItem(
        id: 'due_test_1',
        mode: FinanceMode.daily,
        type: DueType.receivable,
        personName: 'Hasan',
        amount: 750,
        createdAt: DateTime.now(),
      );

      await controller.addDue(due);
      expect(
        controller.duesForMode(FinanceMode.daily).any((d) => d.id == 'due_test_1'),
        isTrue,
      );
      final expectedReceivable = controller.totalReceivable(FinanceMode.daily);
      expect(expectedReceivable, greaterThanOrEqualTo(750));

      await controller.settleDue(
        'due_test_1',
        recordTransaction: true,
        paymentMethod: PaymentMethod.bkash,
      );
      expect(
        controller
            .duesForMode(FinanceMode.daily)
            .firstWhere((d) => d.id == 'due_test_1')
            .isSettled,
        isTrue,
      );
      expect(controller.totalReceivable(FinanceMode.daily), expectedReceivable - 750);
      expect(controller.totalIncome(FinanceMode.daily), beforeIncome + 750);
    });

    test('creates savings goals and deposits funds until complete', () async {
      final goal = SavingsGoal(
        id: 'goal_test_1',
        mode: FinanceMode.study,
        title: 'Course Fee',
        targetAmount: 2000,
        savedAmount: 500,
        createdAt: DateTime.now(),
      );

      await controller.addGoal(goal);
      expect(goal.progress, 0.25);
      expect(goal.isCompleted, isFalse);

      await controller.depositToGoal('goal_test_1', 1500);
      final updated = controller
          .goalsForMode(FinanceMode.study)
          .firstWhere((g) => g.id == 'goal_test_1');
      expect(updated.savedAmount, 2000);
      expect(updated.isCompleted, isTrue);
      expect(updated.remainingAmount, 0);
    });

    test('triggers alerts for payables due within 3 days and low balance',
        () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      await controller.clearAllData();
      expect(controller.activeAlerts(FinanceMode.daily), isEmpty);

      // Add balance above threshold (1000) so only payable alert fires
      await controller.addTransaction(
        TransactionItem(
          id: 'tx_bal_1',
          mode: FinanceMode.daily,
          type: TransactionType.income,
          title: 'Salary',
          amount: 5000,
          categoryId: 'daily_salary',
          paymentMethod: PaymentMethod.cash,
          date: now,
        ),
      );

      // Payable due in 5 days -> should NOT alert yet
      await controller.addDue(
        DueItem(
          id: 'due_far',
          mode: FinanceMode.daily,
          type: DueType.payable,
          personName: 'Far Vendor',
          amount: 400,
          createdAt: now,
          dueDate: today.add(const Duration(days: 5)),
        ),
      );
      expect(controller.activeAlerts(FinanceMode.daily), isEmpty);

      // Payable due in 3 days -> SHOULD alert
      await controller.addDue(
        DueItem(
          id: 'due_soon',
          mode: FinanceMode.daily,
          type: DueType.payable,
          personName: 'Internet Bill',
          amount: 1200,
          createdAt: now,
          dueDate: today.add(const Duration(days: 3)),
        ),
      );
      var alerts = controller.activeAlerts(FinanceMode.daily);
      expect(alerts.length, 1);
      expect(alerts.first.kind, FinanceAlertKind.upcomingPayable);

      // Expense drops balance to 800 (<= 1000 default) -> low balance alert also fires
      await controller.addTransaction(
        TransactionItem(
          id: 'tx_exp_low',
          mode: FinanceMode.daily,
          type: TransactionType.expense,
          title: 'Groceries',
          amount: 4200,
          categoryId: 'daily_groceries',
          paymentMethod: PaymentMethod.cash,
          date: now,
        ),
      );
      alerts = controller.activeAlerts(FinanceMode.daily);
      expect(alerts.any((a) => a.kind == FinanceAlertKind.lowBalance), isTrue);

      // Disabling low balance threshold removes low balance alert
      await controller.setLowBalanceThreshold(0);
      alerts = controller.activeAlerts(FinanceMode.daily);
      expect(alerts.any((a) => a.kind == FinanceAlertKind.lowBalance), isFalse);
      expect(alerts.length, 1);

      // Settling the payable clears its alert
      await controller.settleDue('due_soon', recordTransaction: false);
      expect(controller.activeAlerts(FinanceMode.daily), isEmpty);
    });

    test('adds, toggles, and clears completed checklist items', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorageService.create();
      final controller = FinanceController(storage);
      await controller.init();
      await controller.clearAllData();

      await controller.addChecklistItem(
        ChecklistItem(
          id: 'chk_1',
          mode: FinanceMode.daily,
          title: 'Rice 5kg',
          estimatedAmount: 650,
          createdAt: DateTime.now(),
        ),
      );
      await controller.addChecklistItem(
        ChecklistItem(
          id: 'chk_2',
          mode: FinanceMode.daily,
          title: 'Gas Bill',
          estimatedAmount: 1080,
          createdAt: DateTime.now(),
        ),
      );

      expect(controller.checklistForMode(FinanceMode.daily).length, 2);
      expect(controller.pendingChecklistCount(FinanceMode.daily), 2);
      expect(controller.totalChecklistEstimated(FinanceMode.daily), 1730);
      expect(controller.remainingChecklistEstimated(FinanceMode.daily), 1730);

      await controller.toggleChecklistItem('chk_1');
      expect(controller.pendingChecklistCount(FinanceMode.daily), 1);
      expect(controller.remainingChecklistEstimated(FinanceMode.daily), 1080);

      await controller.clearCompletedChecklist(FinanceMode.daily);
      expect(controller.checklistForMode(FinanceMode.daily).length, 1);
      expect(
        controller.checklistForMode(FinanceMode.daily).first.id,
        'chk_2',
      );
    });

    test('starts new month with carry-forward or zero reset while keeping report history',
        () async {
      final now = DateTime.now();
      final closing = controller.currentBalance(FinanceMode.daily);
      expect(closing, 3530);

      // Start new month carrying balance forward
      await controller.startNewMonth(
        allModes: false,
        carryForwardBalance: true,
        updatedBudgets: {FinanceMode.daily: 30000},
      );

      expect(controller.currentBalance(FinanceMode.daily), 3530);
      expect(controller.totalIncome(FinanceMode.daily), 0);
      expect(controller.totalExpense(FinanceMode.daily), 0);
      expect(controller.currentMonthExpense(FinanceMode.daily), 0);
      expect(controller.activeMonthlyBudget(FinanceMode.daily), 30000);

      // Historical transactions remain available for Month/Year PDF reports
      final reportTx = controller.transactionsForReport(
        year: now.year,
        month: now.month,
        mode: FinanceMode.daily,
      );
      expect(reportTx, isNotEmpty);

      // Start new month without carrying forward resets balance to 0
      await controller.startNewMonth(
        allModes: false,
        carryForwardBalance: false,
      );
      expect(controller.currentBalance(FinanceMode.daily), 0);
    });

    test('generates valid month-wise and year-wise PDF report bytes', () async {
      final now = DateTime.now();
      final monthlyBytes = await PdfReportService.generateReport(
        transactions: controller.transactionsForReport(
          year: now.year,
          month: now.month,
          mode: FinanceMode.daily,
        ),
        year: now.year,
        month: now.month,
        mode: FinanceMode.daily,
        userName: 'Test User',
        currencySymbol: '৳',
      );
      expect(monthlyBytes.length, greaterThan(500));
      expect(String.fromCharCodes(monthlyBytes.take(4)), '%PDF');

      final yearlyBytes = await PdfReportService.generateReport(
        transactions: controller.transactionsForReport(year: now.year),
        year: now.year,
        mode: null,
        userName: 'Test User',
        currencySymbol: '৳',
      );
      expect(yearlyBytes.length, greaterThan(500));
      expect(String.fromCharCodes(yearlyBytes.take(4)), '%PDF');
    });
  });
}
