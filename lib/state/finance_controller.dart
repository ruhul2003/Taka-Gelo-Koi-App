import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../data/local_storage_service.dart';
import '../data/sample_data.dart';
import '../models/app_settings.dart';
import '../models/category_item.dart';
import '../models/checklist_item.dart';
import '../models/due_item.dart';
import '../models/finance_alert.dart';
import '../models/finance_mode.dart';
import '../models/savings_goal.dart';
import '../models/transaction_item.dart';
import '../services/auth_service.dart';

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
  FinanceController(this._storage, {AuthService? authService})
      : _auth = authService ?? LocalAuthService();

  final LocalStorageService _storage;
  final AuthService _auth;

  List<TransactionItem> _transactions = [];
  List<DueItem> _dues = [];
  List<SavingsGoal> _goals = [];
  List<ChecklistItem> _checklist = [];
  final Set<String> _dismissedAlertIds = {};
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
  List<DueItem> get allDues => List.unmodifiable(_dues);
  List<SavingsGoal> get allGoals => List.unmodifiable(_goals);
  List<ChecklistItem> get allChecklistItems => List.unmodifiable(_checklist);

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
    _dues = _storage.loadDues();
    _goals = _storage.loadGoals();
    _checklist = _storage.loadChecklist();

    if (!_storage.isSeeded && _transactions.isEmpty) {
      _transactions = SampleData.buildInitial(isBengali: _settings.isBengali);
      await _storage.saveTransactions(_transactions);
      await _storage.markSeeded();
    }

    if (!_storage.isDuesGoalsSeeded && _dues.isEmpty && _goals.isEmpty) {
      _dues = SampleData.buildInitialDues(isBengali: _settings.isBengali);
      _goals = SampleData.buildInitialGoals(isBengali: _settings.isBengali);
      await _storage.saveDues(_dues);
      await _storage.saveGoals(_goals);
      await _storage.markDuesGoalsSeeded();
    }

    if (!_storage.isChecklistSeeded && _checklist.isEmpty) {
      _checklist =
          SampleData.buildInitialChecklist(isBengali: _settings.isBengali);
      await _storage.saveChecklist(_checklist);
      await _storage.markChecklistSeeded();
    }

    final currentAuth = _auth.currentUser();
    if (_settings.isSignedIn && currentAuth != null) {
      _settings = _settings.copyWith(
        userName: currentAuth.displayName,
        userEmail: currentAuth.email,
      );
    } else if (!_settings.isSignedIn && currentAuth != null) {
      await _auth.signOut();
    } else if (_auth is FirebaseAuthService &&
        currentAuth == null &&
        _settings.userEmail.isNotEmpty) {
      _settings = _settings.copyWith(isSignedIn: false);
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
    final cycleStart = _settings.cycleStartFor(targetMode);

    return _transactions.where((item) {
      if (item.mode != targetMode) return false;
      if (targetPeriod != TimePeriodFilter.all &&
          cycleStart != null &&
          item.date.isBefore(cycleStart)) {
        return false;
      }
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

  /// Active-cycle cumulative current balance for the given (or active) mode.
  double currentBalance([FinanceMode? mode]) {
    final target = mode ?? activeMode;
    final cycleStart = _settings.cycleStartFor(target);
    final opening = _settings.openingBalanceFor(target);
    final txBalance = _transactions
        .where(
          (item) =>
              item.mode == target &&
              (cycleStart == null || !item.date.isBefore(cycleStart)),
        )
        .fold(
          0.0,
          (sum, item) => item.type == TransactionType.income
              ? sum + item.amount
              : sum - item.amount,
        );
    return opening + txBalance;
  }

  /// Active-cycle cumulative balance across Daily, Business, and Study modes.
  double overallCurrentBalance() {
    return FinanceMode.values.fold(
      0.0,
      (sum, mode) => sum + currentBalance(mode),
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
    final cycleStart = _settings.cycleStartFor(targetMode);
    return _transactions
        .where(
          (e) =>
              e.mode == targetMode &&
              e.type == TransactionType.expense &&
              e.date.year == now.year &&
              e.date.month == now.month &&
              (cycleStart == null || !e.date.isBefore(cycleStart)),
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

  // ---------------- DUES & SAVINGS GOALS ----------------

  List<DueItem> duesForMode([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    return _dues.where((d) => d.mode == targetMode).toList();
  }

  double totalReceivable([FinanceMode? mode]) {
    return duesForMode(mode)
        .where((d) => !d.isSettled && d.type == DueType.receivable)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  double totalPayable([FinanceMode? mode]) {
    return duesForMode(mode)
        .where((d) => !d.isSettled && d.type == DueType.payable)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  int openDuesCount([FinanceMode? mode]) {
    return duesForMode(mode).where((d) => !d.isSettled).length;
  }

  List<SavingsGoal> goalsForMode([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    return _goals.where((g) => g.mode == targetMode).toList();
  }

  double totalGoalSaved([FinanceMode? mode]) {
    return goalsForMode(mode).fold(0.0, (sum, g) => sum + g.savedAmount);
  }

  double totalGoalTarget([FinanceMode? mode]) {
    return goalsForMode(mode).fold(0.0, (sum, g) => sum + g.targetAmount);
  }

  // ---------------- CHECKLIST ----------------

  List<ChecklistItem> checklistForMode([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    return _checklist.where((c) => c.mode == targetMode).toList();
  }

  int pendingChecklistCount([FinanceMode? mode]) {
    return checklistForMode(mode).where((c) => !c.isChecked).length;
  }

  double totalChecklistEstimated([FinanceMode? mode]) {
    return checklistForMode(mode)
        .fold(0.0, (sum, c) => sum + (c.estimatedAmount ?? 0));
  }

  double remainingChecklistEstimated([FinanceMode? mode]) {
    return checklistForMode(mode)
        .where((c) => !c.isChecked)
        .fold(0.0, (sum, c) => sum + (c.estimatedAmount ?? 0));
  }

  Future<void> addChecklistItem(ChecklistItem item) async {
    _checklist = [item, ..._checklist]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveChecklist(_checklist);
  }

  Future<void> toggleChecklistItem(String id) async {
    final index = _checklist.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final current = _checklist[index];
    _checklist = List<ChecklistItem>.from(_checklist)
      ..[index] = current.copyWith(isChecked: !current.isChecked);
    notifyListeners();
    await _storage.saveChecklist(_checklist);
  }

  Future<void> deleteChecklistItem(String id) async {
    _checklist = _checklist.where((c) => c.id != id).toList();
    notifyListeners();
    await _storage.saveChecklist(_checklist);
  }

  Future<void> clearCompletedChecklist([FinanceMode? mode]) async {
    final targetMode = mode ?? activeMode;
    _checklist = _checklist
        .where((c) => c.mode != targetMode || !c.isChecked)
        .toList();
    notifyListeners();
    await _storage.saveChecklist(_checklist);
  }

  // ---------------- ALERTS ----------------

  int? daysUntilDue(DueItem due) {
    final target = due.dueDate;
    if (target == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(target.year, target.month, target.day);
    return dueDay.difference(today).inDays;
  }

  List<DueItem> upcomingPayableDues([FinanceMode? mode, int withinDays = 3]) {
    final items = duesForMode(mode).where((due) {
      if (due.isSettled || due.type != DueType.payable) return false;
      final days = daysUntilDue(due);
      return days != null && days <= withinDays;
    }).toList();
    items.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return items;
  }

  bool isLowBalance([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    final threshold = _settings.lowBalanceThreshold;
    if (threshold <= 0) return false;
    final hasTransactions = _transactions.any((t) => t.mode == targetMode);
    if (!hasTransactions) return false;
    return currentBalance(targetMode) <= threshold;
  }

  List<FinanceAlert> triggeredAlerts([FinanceMode? mode]) {
    final targetMode = mode ?? activeMode;
    final isBn = _settings.isBengali;
    final symbol = _settings.currencySymbol;
    final alerts = <FinanceAlert>[];

    for (final due in upcomingPayableDues(targetMode)) {
      final days = daysUntilDue(due)!;
      final isOverdue = days < 0;
      final id = 'alert_due_${due.id}';

      final amountText = AppFormatters.formatCurrency(due.amount, symbol: symbol);
      final timingText = isOverdue
          ? (isBn
              ? '${days.abs()} দিন পার হয়েছে'
              : 'Overdue by ${days.abs()}d')
          : days == 0
              ? (isBn ? 'আজ পরিশোধের তারিখ' : 'Due today')
              : (isBn ? '$days দিনের মধ্যে বাকি' : 'Due in ${days}d');

      alerts.add(
        FinanceAlert(
          id: id,
          kind: isOverdue
              ? FinanceAlertKind.overduePayable
              : FinanceAlertKind.upcomingPayable,
          title: '${due.personName} · $amountText',
          subtitle: timingText,
          dueItem: due,
          daysRemaining: days,
        ),
      );
    }

    if (isLowBalance(targetMode)) {
      final id = 'alert_low_balance_${targetMode.key}';
      final bal = currentBalance(targetMode);
      final balText = AppFormatters.formatCurrency(bal, symbol: symbol);
      final limitText = AppFormatters.formatCurrency(
        _settings.lowBalanceThreshold,
        symbol: symbol,
      );
      alerts.add(
        FinanceAlert(
          id: id,
          kind: FinanceAlertKind.lowBalance,
          title: isBn ? 'ব্যালেন্স কম সতর্কতা' : 'Low Balance Alert',
          subtitle: isBn
              ? 'বর্তমান ব্যালেন্স $balText ($limitText এর নিচে)'
              : 'Balance $balText (below $limitText)',
        ),
      );
    }

    return alerts;
  }

  List<FinanceAlert> activeAlerts([FinanceMode? mode]) {
    return triggeredAlerts(mode)
        .where((a) => !_dismissedAlertIds.contains(a.id))
        .toList();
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

  Future<void> addDue(DueItem due) async {
    _dues = [due, ..._dues]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveDues(_dues);
  }

  Future<void> updateDue(DueItem updated) async {
    _dues = _dues
        .map((item) => item.id == updated.id ? updated : item)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveDues(_dues);
  }

  Future<void> deleteDue(String id) async {
    _dues = _dues.where((item) => item.id != id).toList();
    notifyListeners();
    await _storage.saveDues(_dues);
  }

  Future<void> settleDue(
    String id, {
    bool recordTransaction = true,
    PaymentMethod paymentMethod = PaymentMethod.cash,
  }) async {
    final index = _dues.indexWhere((d) => d.id == id);
    if (index == -1) return;
    final due = _dues[index];
    if (due.isSettled) return;

    final now = DateTime.now();
    _dues = List<DueItem>.from(_dues)
      ..[index] = due.copyWith(isSettled: true, settledAt: now);

    if (recordTransaction) {
      final isReceivable = due.type == DueType.receivable;
      final txType =
          isReceivable ? TransactionType.income : TransactionType.expense;
      final categoryId = switch (due.mode) {
        FinanceMode.daily =>
          isReceivable ? 'daily_other_in' : 'daily_other_out',
        FinanceMode.business =>
          isReceivable ? 'biz_customer_pay' : 'biz_operating',
        FinanceMode.study =>
          isReceivable ? 'study_pocket_in' : 'study_pocket_out',
      };
      final titlePrefix = _settings.isBengali
          ? (isReceivable ? 'পাওনা আদায়' : 'দেনা পরিশোধ')
          : (isReceivable ? 'Due received' : 'Due paid');
      final tx = TransactionItem(
        id: 'tx_due_${now.microsecondsSinceEpoch}',
        mode: due.mode,
        type: txType,
        title: '$titlePrefix: ${due.personName}',
        amount: due.amount,
        categoryId: categoryId,
        paymentMethod: paymentMethod,
        date: now,
        counterparty: due.personName,
        note: due.note,
      );
      _transactions = [tx, ..._transactions]
        ..sort((a, b) => b.date.compareTo(a.date));
      await _storage.saveTransactions(_transactions);
    }

    notifyListeners();
    await _storage.saveDues(_dues);
  }

  Future<void> addGoal(SavingsGoal goal) async {
    _goals = [goal, ..._goals]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> updateGoal(SavingsGoal updated) async {
    _goals = _goals
        .map((item) => item.id == updated.id ? updated : item)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> deleteGoal(String id) async {
    _goals = _goals.where((item) => item.id != id).toList();
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> depositToGoal(String id, double amount) async {
    if (amount <= 0) return;
    final index = _goals.indexWhere((g) => g.id == id);
    if (index == -1) return;
    final goal = _goals[index];
    _goals = List<SavingsGoal>.from(_goals)
      ..[index] = goal.copyWith(savedAmount: goal.savedAmount + amount);
    notifyListeners();
    await _storage.saveGoals(_goals);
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

  Future<void> completeAuth({
    String? name,
    String? email,
    bool rememberMe = true,
  }) async {
    final trimmedName = name?.trim();
    final trimmedEmail = email?.trim();
    _settings = _settings.copyWith(
      userName: (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : _settings.userName,
      userEmail: (trimmedEmail != null && trimmedEmail.isNotEmpty)
          ? trimmedEmail
          : _settings.userEmail,
      isSignedIn: true,
    );
    notifyListeners();
    await _storage.saveSettings(
      rememberMe ? _settings : _settings.copyWith(isSignedIn: false),
    );
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final account = await _auth.signUpWithEmail(
      name: name,
      email: email,
      password: password,
    );
    await completeAuth(
      name: account.displayName,
      email: account.email,
      rememberMe: rememberMe,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final account = await _auth.signInWithEmail(
      email: email,
      password: password,
    );
    await completeAuth(
      name: account.displayName,
      email: account.email,
      rememberMe: rememberMe,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordReset(email);
  }

  Future<void> signInWithGoogle({bool rememberMe = true}) async {
    final account = await _auth.signInWithGoogle();
    await completeAuth(
      name: account.displayName,
      email: account.email,
      rememberMe: rememberMe,
    );
  }

  Future<void> signInAsGuest({bool rememberMe = true}) async {
    final account = await _auth.signInAsGuest();
    await completeAuth(
      name: account.displayName,
      email: account.email,
      rememberMe: rememberMe,
    );
  }

  bool get canVerifyWithPassword => _auth.hasPasswordAccount;

  Future<void> verifyCurrentPassword(String password) {
    return _auth.verifyCurrentPassword(password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _settings = _settings.copyWith(isSignedIn: false);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> deleteAccount() async {
    await _auth.deleteAccount();
    _transactions = [];
    _dues = [];
    _goals = [];
    _checklist = [];
    _dismissedAlertIds.clear();
    _settings = _settings.copyWith(
      isSignedIn: false,
      userName: 'Guest User',
      userEmail: '',
    );
    notifyListeners();
    await _storage.saveTransactions(_transactions);
    await _storage.saveDues(_dues);
    await _storage.saveGoals(_goals);
    await _storage.saveChecklist(_checklist);
    await _storage.saveSettings(_settings);
  }

  Future<void> setMonthlyBudget(FinanceMode mode, double amount) async {
    final updated = Map<FinanceMode, double>.from(_settings.monthlyBudgets);
    updated[mode] = amount.clamp(0, 100000000);
    _settings = _settings.copyWith(monthlyBudgets: updated);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setLowBalanceThreshold(double threshold) async {
    final clamped = threshold.clamp(0.0, 100000000.0);
    _settings = _settings.copyWith(lowBalanceThreshold: clamped);
    _dismissedAlertIds
        .removeWhere((id) => id.startsWith('alert_low_balance_'));
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  void dismissAlert(String alertId) {
    if (_dismissedAlertIds.add(alertId)) {
      notifyListeners();
    }
  }

  Future<void> startNewMonth({
    required bool allModes,
    required bool carryForwardBalance,
    Map<FinanceMode, double>? updatedBudgets,
  }) async {
    final now = DateTime.now();
    final targets = allModes ? FinanceMode.values : [activeMode];
    final nextCycleStarts = Map<FinanceMode, DateTime>.from(
      _settings.monthCycleStarts ?? const {},
    );
    final nextOpenings = Map<FinanceMode, double>.from(
      _settings.openingBalances ?? const {},
    );
    final nextBudgets =
        Map<FinanceMode, double>.from(_settings.monthlyBudgets);

    for (final mode in targets) {
      final closing = currentBalance(mode);
      nextCycleStarts[mode] = now;
      nextOpenings[mode] = carryForwardBalance ? closing : 0.0;
      if (updatedBudgets != null && updatedBudgets.containsKey(mode)) {
        nextBudgets[mode] = updatedBudgets[mode]!.clamp(0, 100000000);
      }
    }

    _settings = _settings.copyWith(
      monthCycleStarts: nextCycleStarts,
      openingBalances: nextOpenings,
      monthlyBudgets: nextBudgets,
    );
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  /// Returns all historical transactions matching the given [year] (and optional
  /// [month] / [mode]) for PDF reporting, ignoring active cycle rollovers.
  List<TransactionItem> transactionsForReport({
    required int year,
    int? month,
    FinanceMode? mode,
  }) {
    return _transactions.where((item) {
      if (mode != null && item.mode != mode) return false;
      if (item.date.year != year) return false;
      if (month != null && item.date.month != month) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<int> availableReportYears() {
    final years = <int>{DateTime.now().year};
    for (final tx in _transactions) {
      years.add(tx.date.year);
    }
    final list = years.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  Future<void> loadDemoData() async {
    _transactions = SampleData.buildInitial(isBengali: _settings.isBengali);
    _dues = SampleData.buildInitialDues(isBengali: _settings.isBengali);
    _goals = SampleData.buildInitialGoals(isBengali: _settings.isBengali);
    _checklist =
        SampleData.buildInitialChecklist(isBengali: _settings.isBengali);
    _settings = _settings.copyWith(
      monthCycleStarts: const {},
      openingBalances: const {},
    );
    await _storage.markSeeded();
    await _storage.markDuesGoalsSeeded();
    await _storage.markChecklistSeeded();
    notifyListeners();
    await _storage.saveSettings(_settings);
    await _storage.saveTransactions(_transactions);
    await _storage.saveDues(_dues);
    await _storage.saveGoals(_goals);
    await _storage.saveChecklist(_checklist);
  }

  Future<void> clearAllData() async {
    _transactions = [];
    _dues = [];
    _goals = [];
    _checklist = [];
    _settings = _settings.copyWith(
      monthCycleStarts: const {},
      openingBalances: const {},
    );
    await _storage.markSeeded();
    await _storage.markDuesGoalsSeeded();
    await _storage.markChecklistSeeded();
    notifyListeners();
    await _storage.saveSettings(_settings);
    await _storage.saveTransactions(_transactions);
    await _storage.saveDues(_dues);
    await _storage.saveGoals(_goals);
    await _storage.saveChecklist(_checklist);
  }

  String exportAsJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Taka Gelo Koi',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'transactions': _transactions.map((e) => e.toJson()).toList(),
      'dues': _dues.map((e) => e.toJson()).toList(),
      'goals': _goals.map((e) => e.toJson()).toList(),
      'checklist': _checklist.map((e) => e.toJson()).toList(),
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
