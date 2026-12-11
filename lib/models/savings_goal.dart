import 'finance_mode.dart';

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.mode,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.createdAt,
    this.targetDate,
    this.note = '',
  });

  final String id;
  final FinanceMode mode;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime createdAt;
  final DateTime? targetDate;
  final String note;

  double get remainingAmount {
    final remaining = targetAmount - savedAmount;
    return remaining > 0 ? remaining : 0;
  }

  double get progress {
    if (targetAmount <= 0) return 0;
    return (savedAmount / targetAmount).clamp(0.0, 1.0);
  }

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  SavingsGoal copyWith({
    String? id,
    FinanceMode? mode,
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? createdAt,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? note,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      createdAt: createdAt ?? this.createdAt,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.key,
      'title': title,
      'targetAmount': targetAmount,
      'savedAmount': savedAmount,
      'createdAt': createdAt.toIso8601String(),
      'targetDate': targetDate?.toIso8601String(),
      'note': note,
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    final rawTargetDate = json['targetDate'] as String?;
    return SavingsGoal(
      id: json['id'] as String? ?? '',
      mode: FinanceMode.fromKey(json['mode'] as String?),
      title: json['title'] as String? ?? '',
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0,
      savedAmount: (json['savedAmount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      targetDate:
          rawTargetDate != null ? DateTime.tryParse(rawTargetDate) : null,
      note: json['note'] as String? ?? '',
    );
  }
}
