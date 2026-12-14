import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/checklist_item.dart';
import '../models/due_item.dart';
import '../models/savings_goal.dart';
import '../models/transaction_item.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  static const String _transactionsKey = 'taka_gelo_koi_transactions_v1';
  static const String _settingsKey = 'taka_gelo_koi_settings_v1';
  static const String _seededKey = 'taka_gelo_koi_seeded_v1';
  static const String _duesKey = 'taka_gelo_koi_dues_v1';
  static const String _goalsKey = 'taka_gelo_koi_goals_v1';
  static const String _duesGoalsSeededKey = 'taka_gelo_koi_dues_goals_seeded_v1';
  static const String _checklistKey = 'taka_gelo_koi_checklist_v1';
  static const String _checklistSeededKey = 'taka_gelo_koi_checklist_seeded_v1';
  static const String _offlineAuthAccountsKey = 'taka_gelo_koi_offline_accounts_v1';
  static const String _offlineActiveSessionKey = 'taka_gelo_koi_offline_session_v1';

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  bool get isSeeded => _prefs.getBool(_seededKey) ?? false;

  Future<void> markSeeded() => _prefs.setBool(_seededKey, true);

  bool get isDuesGoalsSeeded => _prefs.getBool(_duesGoalsSeededKey) ?? false;

  Future<void> markDuesGoalsSeeded() =>
      _prefs.setBool(_duesGoalsSeededKey, true);

  bool get isChecklistSeeded => _prefs.getBool(_checklistSeededKey) ?? false;

  Future<void> markChecklistSeeded() =>
      _prefs.setBool(_checklistSeededKey, true);

  List<TransactionItem> loadTransactions() {
    final raw = _prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TransactionItem.fromJson)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTransactions(List<TransactionItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_transactionsKey, encoded);
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  List<DueItem> loadDues() {
    final raw = _prefs.getString(_duesKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DueItem.fromJson)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveDues(List<DueItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_duesKey, encoded);
  }

  List<SavingsGoal> loadGoals() {
    final raw = _prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SavingsGoal.fromJson)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveGoals(List<SavingsGoal> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_goalsKey, encoded);
  }

  List<ChecklistItem> loadChecklist() {
    final raw = _prefs.getString(_checklistKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItem.fromJson)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveChecklist(List<ChecklistItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_checklistKey, encoded);
  }

  Map<String, Map<String, dynamic>> loadOfflineAuthAccounts() {
    final raw = _prefs.getString(_offlineAuthAccountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          value is Map<String, dynamic>
              ? value
              : Map<String, dynamic>.from(value as Map),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveOfflineAuthAccounts(
    Map<String, Map<String, dynamic>> accounts,
  ) async {
    await _prefs.setString(_offlineAuthAccountsKey, jsonEncode(accounts));
  }

  Map<String, dynamic>? loadOfflineActiveSession() {
    final raw = _prefs.getString(_offlineActiveSessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveOfflineActiveSession(Map<String, dynamic> session) async {
    await _prefs.setString(_offlineActiveSessionKey, jsonEncode(session));
  }

  Future<void> clearOfflineActiveSession() async {
    await _prefs.remove(_offlineActiveSessionKey);
  }
}
