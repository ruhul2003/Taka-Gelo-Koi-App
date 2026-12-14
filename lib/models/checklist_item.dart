import 'finance_mode.dart';

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.mode,
    required this.title,
    this.estimatedAmount,
    this.isChecked = false,
    required this.createdAt,
  });

  final String id;
  final FinanceMode mode;
  final String title;
  final double? estimatedAmount;
  final bool isChecked;
  final DateTime createdAt;

  ChecklistItem copyWith({
    String? id,
    FinanceMode? mode,
    String? title,
    double? estimatedAmount,
    bool clearEstimatedAmount = false,
    bool? isChecked,
    DateTime? createdAt,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      title: title ?? this.title,
      estimatedAmount: clearEstimatedAmount
          ? null
          : (estimatedAmount ?? this.estimatedAmount),
      isChecked: isChecked ?? this.isChecked,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.key,
      'title': title,
      'estimatedAmount': estimatedAmount,
      'isChecked': isChecked,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      mode: FinanceMode.fromKey(json['mode'] as String?),
      title: json['title'] as String? ?? '',
      estimatedAmount: (json['estimatedAmount'] as num?)?.toDouble(),
      isChecked: json['isChecked'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
