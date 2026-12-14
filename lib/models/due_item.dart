import 'finance_mode.dart';

enum DueType {
  receivable,
  payable,
}

class DueItem {
  const DueItem({
    required this.id,
    required this.mode,
    required this.type,
    required this.personName,
    required this.amount,
    required this.createdAt,
    this.dueDate,
    this.note = '',
    this.isSettled = false,
    this.settledAt,
  });

  final String id;
  final FinanceMode mode;
  final DueType type;
  final String personName;
  final double amount;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String note;
  final bool isSettled;
  final DateTime? settledAt;

  DueItem copyWith({
    String? id,
    FinanceMode? mode,
    DueType? type,
    String? personName,
    double? amount,
    DateTime? createdAt,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? note,
    bool? isSettled,
    DateTime? settledAt,
  }) {
    return DueItem(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      type: type ?? this.type,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      note: note ?? this.note,
      isSettled: isSettled ?? this.isSettled,
      settledAt: settledAt ?? this.settledAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.key,
      'type': type.name,
      'personName': personName,
      'amount': amount,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'note': note,
      'isSettled': isSettled,
      'settledAt': settledAt?.toIso8601String(),
    };
  }

  factory DueItem.fromJson(Map<String, dynamic> json) {
    final rawDueDate = json['dueDate'] as String?;
    final rawSettledAt = json['settledAt'] as String?;
    return DueItem(
      id: json['id'] as String? ?? '',
      mode: FinanceMode.fromKey(json['mode'] as String?),
      type: json['type'] == DueType.payable.name
          ? DueType.payable
          : DueType.receivable,
      personName: json['personName'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      dueDate: rawDueDate != null ? DateTime.tryParse(rawDueDate) : null,
      note: json['note'] as String? ?? '',
      isSettled: json['isSettled'] as bool? ?? false,
      settledAt: rawSettledAt != null ? DateTime.tryParse(rawSettledAt) : null,
    );
  }
}
