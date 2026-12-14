import 'finance_mode.dart';

enum AppLanguage {
  bn,
  en;

  static AppLanguage fromKey(String? key) {
    return key == 'en' ? AppLanguage.en : AppLanguage.bn;
  }
}

enum AppThemeChoice {
  dark,
  light,
  system;

  static AppThemeChoice fromKey(String? key) {
    return AppThemeChoice.values.firstWhere(
      (choice) => choice.name == key,
      orElse: () => AppThemeChoice.dark,
    );
  }
}

class AppSettings {
  const AppSettings({
    this.language = AppLanguage.bn,
    this.themeChoice = AppThemeChoice.light,
    this.currencySymbol = '৳',
    this.activeMode = FinanceMode.daily,
    this.userName = 'Guest User',
    this.userEmail = '',
    this.isSignedIn = false,
    this.lowBalanceThreshold = 1000,
    this.monthlyBudgets = const {
      FinanceMode.daily: 25000,
      FinanceMode.business: 60000,
      FinanceMode.study: 12000,
    },
    this.monthCycleStarts = const {},
    this.openingBalances = const {},
  });

  final AppLanguage language;
  final AppThemeChoice themeChoice;
  final String currencySymbol;
  final FinanceMode activeMode;
  final String userName;
  final String userEmail;
  final bool isSignedIn;
  final double lowBalanceThreshold;
  final Map<FinanceMode, double> monthlyBudgets;
  final Map<FinanceMode, DateTime>? monthCycleStarts;
  final Map<FinanceMode, double>? openingBalances;

  bool get isBengali => language == AppLanguage.bn;

  double budgetFor(FinanceMode mode) => monthlyBudgets[mode] ?? 15000;

  DateTime? cycleStartFor(FinanceMode mode) => monthCycleStarts?[mode];

  double openingBalanceFor(FinanceMode mode) => openingBalances?[mode] ?? 0.0;

  AppSettings copyWith({
    AppLanguage? language,
    AppThemeChoice? themeChoice,
    String? currencySymbol,
    FinanceMode? activeMode,
    String? userName,
    String? userEmail,
    bool? isSignedIn,
    double? lowBalanceThreshold,
    Map<FinanceMode, double>? monthlyBudgets,
    Map<FinanceMode, DateTime>? monthCycleStarts,
    Map<FinanceMode, double>? openingBalances,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeChoice: themeChoice ?? this.themeChoice,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      activeMode: activeMode ?? this.activeMode,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      lowBalanceThreshold: lowBalanceThreshold ?? this.lowBalanceThreshold,
      monthlyBudgets: monthlyBudgets ?? this.monthlyBudgets,
      monthCycleStarts:
          monthCycleStarts ?? this.monthCycleStarts ?? const {},
      openingBalances: openingBalances ?? this.openingBalances ?? const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language.name,
      'themeChoice': themeChoice.name,
      'currencySymbol': currencySymbol,
      'activeMode': activeMode.key,
      'userName': userName,
      'userEmail': userEmail,
      'isSignedIn': isSignedIn,
      'lowBalanceThreshold': lowBalanceThreshold,
      'monthlyBudgets': {
        for (final entry in monthlyBudgets.entries) entry.key.key: entry.value,
      },
      'monthCycleStarts': {
        for (final entry in (monthCycleStarts ?? const {}).entries)
          entry.key.key: entry.value.toIso8601String(),
      },
      'openingBalances': {
        for (final entry in (openingBalances ?? const {}).entries)
          entry.key.key: entry.value,
      },
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawBudgets = json['monthlyBudgets'] as Map<String, dynamic>?;
    final budgets = <FinanceMode, double>{
      FinanceMode.daily: 25000,
      FinanceMode.business: 60000,
      FinanceMode.study: 12000,
    };
    if (rawBudgets != null) {
      for (final mode in FinanceMode.values) {
        final value = rawBudgets[mode.key];
        if (value is num) {
          budgets[mode] = value.toDouble();
        }
      }
    }

    final rawCycleStarts = json['monthCycleStarts'] as Map<String, dynamic>?;
    final cycleStarts = <FinanceMode, DateTime>{};
    if (rawCycleStarts != null) {
      for (final mode in FinanceMode.values) {
        final raw = rawCycleStarts[mode.key] as String?;
        final parsed = raw == null ? null : DateTime.tryParse(raw);
        if (parsed != null) {
          cycleStarts[mode] = parsed;
        }
      }
    }

    final rawOpening = json['openingBalances'] as Map<String, dynamic>?;
    final openings = <FinanceMode, double>{};
    if (rawOpening != null) {
      for (final mode in FinanceMode.values) {
        final value = rawOpening[mode.key];
        if (value is num) {
          openings[mode] = value.toDouble();
        }
      }
    }

    return AppSettings(
      language: AppLanguage.fromKey(json['language'] as String?),
      themeChoice: AppThemeChoice.fromKey(json['themeChoice'] as String?),
      currencySymbol: json['currencySymbol'] as String? ?? '৳',
      activeMode: FinanceMode.fromKey(json['activeMode'] as String?),
      userName: json['userName'] as String? ?? 'Guest User',
      userEmail: json['userEmail'] as String? ?? '',
      isSignedIn: json['isSignedIn'] as bool? ?? false,
      lowBalanceThreshold:
          (json['lowBalanceThreshold'] as num?)?.toDouble() ?? 1000,
      monthlyBudgets: budgets,
      monthCycleStarts: cycleStarts,
      openingBalances: openings,
    );
  }
}
