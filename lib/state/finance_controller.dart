import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/local_storage_service.dart';
import '../data/sample_data.dart';
import '../models/app_settings.dart';
import '../models/category_item.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';

enum TimePeriodFilter {
  today,
  week,
  month,
  all,
}

enum BusinessFilter {
  all,
  sales,
  customerPayments,
  operating,
}

class CategorySummary {
  const CategorySummary({
    required this.category,
    required this.total,
    required this.percentage,
  });

  final CategoryItem category;
  final double total;
  final double percentage;
}

class DailyCashflowBucket {
  const DailyCashflowBucket({
    required this.date,
    required this.income,
    required this.expense,
  });

  final DateTime date;
  final double income;
  final double expense;
}

class FinanceController extends ChangeNotifier {
  FinanceController(this._storage);

  final LocalStorageService _storage;

  List<TransactionItem> _transactions = [];
  AppSettings _settings = const AppSettings();
  TimePeriodFilter _periodFilter = TimePeriodFilter.month;
  BusinessFilter _businessFilter = BusinessFilter.all;
  bool _initialized = false;

  bool get initialized => _initialized;
  AppSettings get settings => _settings;
  FinanceMode get activeMode => _settings.activeMode;
  TimePeriodFilter get periodFilter => _periodFilter;
  BusinessFilter get businessFilter => _businessFilter;
  List<TransactionItem> get allTransactions => List.unmodifiable(_transactions);

  ThemeMode get themeMode {
    switch (_settings.themeChoice) {
      case AppThemeChoice.dark:
        return ThemeMode.dark;
      case AppThemeChoice.light:
        return ThemeMode.light;
      case AppThemeChoice.system:
        return ThemeMode.system;
    }
  }

  Future<void> init() async {
    _settings = _storage.loadSettings();
    _transactions = _storage.loadTransactions();

    if (!_storage.isSeeded && _transactions.isEmpty) {
      _transactions = SampleData.buildInitial(isBengali: _settings.isBengali);
      await _storage.saveTransactions(_transactions);
      await _storage.markSeeded();
    }

    _initialized = true;
    notifyListeners();
  }

  List<TransactionItem> transactionsForMode({
    FinanceMode? mode,
    TimePeriodFilter? period,
  }) {
    final targetMode = mode ?? activeMode;
    final targetPeriod = period ?? _periodFilter;

    return _transactions.where((item) {
      if (item.mode != targetMode) return false;
      if (!_matchesPeriod(item.date, targetPeriod)) return false;

      if (targetMode == FinanceMode.business) {
        switch (_businessFilter) {
          case BusinessFilter.all:
            break;
          case BusinessFilter.sales:
            if (item.categoryId != 'biz_sales' &&
                item.categoryId != 'biz_service') {
              return false;
            }
            break;
          case BusinessFilter.customerPayments:
            if (item.categoryId != 'biz_customer_pay') return false;
            break;
          case BusinessFilter.operating:
            if (item.type != TransactionType.expense) return false;
            break;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  bool _matchesPeriod(DateTime date, TimePeriodFilter period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDay = DateTime(date.year, date.month, date.day);

    switch (period) {
      case TimePeriodFilter.today:
        return itemDay == today;
      case TimePeriodFilter.week:
        final weekStart = today.subtract(const Duration(days: 6));
        return !itemDay.isBefore(weekStart);
      case TimePeriodFilter.month:
        return date.year == now.year && date.month == now.month;
      case TimePeriodFilter.all:
        return true;
    }
  }

  double totalIncome([FinanceMode? mode, TimePeriodFilter? period]) {
    return transactionsForMode(mode: mode, period: period)
        .where((e) => e.type == TransactionType.income)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double totalExpense([FinanceMode? mode, TimePeriodFilter? period]) {
    return transactionsForMode(mode: mode, period: period)
        .where((e) => e.type == TransactionType.expense)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double balance([FinanceMode? mode, TimePeriodFilter? period]) {
    return totalIncome(mode, period) - totalExpense(mode, period);
  }

  /// All-time cumulative current balance for the given (or active) mode.
  double currentBalance([FinanceMode? mode]) {
    return balance(mode ?? activeMode, TimePeriodFilter.all);
  }

  /// All-time cumulative balance across Daily, Business, and Study modes.
  double overallCurrentBalance() {
    return _transactions.fold(
      0.0,
      (sum, item) =>
          item.type == TransactionType.income ? sum + item.amount : sum - item.amount,
    );
  }

  double profitMarginPercent() {
    final inc = totalIncome(FinanceMode.business);
    if (inc <= 0) return 0;
    return ((inc - totalExpense(FinanceMode.business)) / inc) * 100;
  }

  double savingsRatePercent() {
    final inc = totalIncome();
    if (inc <= 0) return 0;
    final rate = ((inc - totalExpense()) / inc) * 100;
    return rate.clamp(-100.0, 100.0);
  }

  /// Study mode split: academic vs pocket/living expenses.
  ({double academic, double pocket}) studyExpenseSplit() {
    var academic = 0.0;
    var pocket = 0.0;
    final items = transactionsForMode(mode: FinanceMode.study)
        .where((e) => e.type == TransactionType.expense);

    for (final item in items) {
      final cat = AppCategories.byId(
        item.categoryId,
        FinanceMode.study,
        TransactionType.expense,
      );
      if (cat.isAcademic) {
        academic += item.amount;
      } else {
        pocket += item.amount;
      }
    }
    return (academic: academic, pocket: pocket);
  }

  double currentMonthExpense([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    final now = DateTime.now();
    return _transactions
        .where(
          (e) =>
              e.mode == targetMode &&
              e.type == TransactionType.expense &&
              e.date.year == now.year &&
              e.date.month == now.month,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double activeMonthlyBudget([FinanceMode? mode]) {
    return _settings.budgetFor(mode ?? activeMode);
  }

  List<CategorySummary> expenseCategoryBreakdown([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    final expenses = transactionsForMode(mode: targetMode)
        .where((e) => e.type == TransactionType.expense)
        .toList();

    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    if (total <= 0) return [];

    final grouped = <String, double>{};
    for (final item in expenses) {
      grouped.update(
        item.categoryId,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }

    final list = grouped.entries.map((entry) {
      final category = AppCategories.byId(
        entry.key,
        targetMode,
        TransactionType.expense,
      );
      return CategorySummary(
        category: category,
        total: entry.value,
        percentage: (entry.value / total) * 100,
      );
    }).toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return list;
  }

  List<DailyCashflowBucket> last7DaysCashflow([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final buckets = <DailyCashflowBucket>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      var inc = 0.0;
      var exp = 0.0;
      for (final item in _transactions) {
        if (item.mode != targetMode) continue;
        if (item.date.year == day.year &&
            item.date.month == day.month &&
            item.date.day == day.day) {
          if (item.type == TransactionType.income) {
            inc += item.amount;
          } else {
            exp += item.amount;
          }
        }
      }
      buckets.add(DailyCashflowBucket(date: day, income: inc, expense: exp));
    }
    return buckets;
  }

  double averageDailyExpense() {
    final expenses = transactionsForMode()
        .where((e) => e.type == TransactionType.expense)
        .toList();
    if (expenses.isEmpty) return 0;

    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final uniqueDays = expenses
        .map((e) => '${e.date.year}-${e.date.month}-${e.date.day}')
        .toSet()
        .length;

    return total / (uniqueDays > 0 ? uniqueDays : 1);
  }

  // ---------------- MUTATIONS ----------------

  Future<void> setActiveMode(FinanceMode mode) async {
    if (_settings.activeMode == mode) return;
    _settings = _settings.copyWith(activeMode: mode);
    if (mode != FinanceMode.business) {
      _businessFilter = BusinessFilter.all;
    }
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  void setPeriodFilter(TimePeriodFilter filter) {
    if (_periodFilter == filter) return;
    _periodFilter = filter;
    notifyListeners();
  }

  void setBusinessFilter(BusinessFilter filter) {
    if (_businessFilter == filter) return;
    _businessFilter = filter;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionItem item) async {
    _transactions = [item, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> updateTransaction(TransactionItem updated) async {
    _transactions = _transactions
        .map((item) => item.id == updated.id ? updated : item)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> deleteTransaction(String id) async {
    _transactions = _transactions.where((item) => item.id != id).toList();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> setLanguage(AppLanguage language) async {
    _settings = _settings.copyWith(language: language);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setThemeChoice(AppThemeChoice choice) async {
    _settings = _settings.copyWith(themeChoice: choice);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _settings = _settings.copyWith(currencySymbol: symbol);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _settings = _settings.copyWith(userName: trimmed);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setMonthlyBudget(FinanceMode mode, double amount) async {
    final updated = Map<FinanceMode, double>.from(_settings.monthlyBudgets);
    updated[mode] = amount.clamp(0, 100000000);
    _settings = _settings.copyWith(monthlyBudgets: updated);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> loadDemoData() async {
    _transactions = SampleData.buildInitial(isBengali: _settings.isBengali);
    await _storage.markSeeded();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> clearAllData() async {
    _transactions = [];
    await _storage.markSeeded();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  String exportAsJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Taka Gelo Koi',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'transactions': _transactions.map((e) => e.toJson()).toList(),
    });
  }

  String exportAsCsv() {
    final buffer = StringBuffer(
      'id,mode,type,title,amount,categoryId,paymentMethod,date,counterparty,note\n',
    );
    String esc(String value) => '"${value.replaceAll('"', '""')}"';

    for (final item in _transactions) {
      buffer.writeln(
        [
          esc(item.id),
          esc(item.mode.key),
          esc(item.type.name),
          esc(item.title),
          item.amount.toStringAsFixed(2),
          esc(item.categoryId),
          esc(item.paymentMethod.name),
          esc(item.date.toIso8601String()),
          esc(item.counterparty),
          esc(item.note),
        ].join(','),
      );
    }
    return buffer.toString();
  }
}
