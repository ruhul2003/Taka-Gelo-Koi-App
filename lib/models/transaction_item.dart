import 'finance_mode.dart';

enum TransactionType {
  income,
  expense;

  static TransactionType fromKey(String? key) {
    return key == 'income' ? TransactionType.income : TransactionType.expense;
  }
}

enum PaymentMethod {
  cash,
  bkash,
  nagad,
  bankCard;

  static PaymentMethod fromKey(String? key) {
    return PaymentMethod.values.firstWhere(
      (method) => method.name == key,
      orElse: () => PaymentMethod.cash,
    );
  }

  String label(bool isBengali) {
    switch (this) {
      case PaymentMethod.cash:
        return isBengali ? 'নগদ' : 'Cash';
      case PaymentMethod.bkash:
        return isBengali ? 'বিকাশ' : 'bKash';
      case PaymentMethod.nagad:
        return isBengali ? 'নগদ অ্যাপ' : 'Nagad';
      case PaymentMethod.bankCard:
        return isBengali ? 'ব্যাংক / কার্ড' : 'Bank / Card';
    }
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.mode,
    required this.type,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.paymentMethod,
    required this.date,
    this.note = '',
    this.counterparty = '',
  });

  final String id;
  final FinanceMode mode;
  final TransactionType type;
  final String title;
  final double amount;
  final String categoryId;
  final PaymentMethod paymentMethod;
  final DateTime date;
  final String note;

  /// Optional customer, client, or supplier name (highlighted in Business mode).
  final String counterparty;

  TransactionItem copyWith({
    String? id,
    FinanceMode? mode,
    TransactionType? type,
    String? title,
    double? amount,
    String? categoryId,
    PaymentMethod? paymentMethod,
    DateTime? date,
    String? note,
    String? counterparty,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      type: type ?? this.type,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      note: note ?? this.note,
      counterparty: counterparty ?? this.counterparty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.key,
      'type': type.name,
      'title': title,
      'amount': amount,
      'categoryId': categoryId,
      'paymentMethod': paymentMethod.name,
      'date': date.toIso8601String(),
      'note': note,
      'counterparty': counterparty,
    };
  }

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String? ?? '',
      mode: FinanceMode.fromKey(json['mode'] as String?),
      type: TransactionType.fromKey(json['type'] as String?),
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      categoryId: json['categoryId'] as String? ?? '',
      paymentMethod: PaymentMethod.fromKey(json['paymentMethod'] as String?),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
      counterparty: json['counterparty'] as String? ?? '',
    );
  }
}
