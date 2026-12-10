import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taka_gelo_koi/core/utils/formatters.dart';
import 'package:taka_gelo_koi/data/local_storage_service.dart';
import 'package:taka_gelo_koi/models/finance_mode.dart';
import 'package:taka_gelo_koi/models/transaction_item.dart';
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
    });
  });
}
