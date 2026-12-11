import 'due_item.dart';

enum FinanceAlertKind {
  overduePayable,
  upcomingPayable,
  lowBalance,
}

class FinanceAlert {
  const FinanceAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.dueItem,
    this.daysRemaining,
  });

  final String id;
  final FinanceAlertKind kind;
  final String title;
  final String subtitle;
  final DueItem? dueItem;
  final int? daysRemaining;
}
