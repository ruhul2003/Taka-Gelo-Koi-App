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

  bool get isBengali => language == AppLanguage.bn;

  double budgetFor(FinanceMode mode) => monthlyBudgets[mode] ?? 15000;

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
    );
  }
}
