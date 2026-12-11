import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/due_item.dart';
import '../models/finance_mode.dart';
import '../models/savings_goal.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/midnight_top_header.dart';
import '../widgets/minimal_card.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/wave_curve_clipper.dart';

enum _DueFilter { all, receivable, payable, settled }

class DuesGoalsScreen extends StatefulWidget {
  const DuesGoalsScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.initialSection = 0,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;
  final int initialSection;

  @override
  State<DuesGoalsScreen> createState() => _DuesGoalsScreenState();
}

class _DuesGoalsScreenState extends State<DuesGoalsScreen> {
  late int _sectionIndex;
  _DueFilter _dueFilter = _DueFilter.all;

  @override
  void initState() {
    super.initState();
    _sectionIndex = widget.initialSection.clamp(0, 1);
  }

  @override
  void didUpdateWidget(covariant DuesGoalsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection) {
      _sectionIndex = widget.initialSection.clamp(0, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor = isDark ? AppColors.darkBg : AppColors.lavenderSheet;
    final scheme = Theme.of(context).colorScheme;

    final receivableTotal = controller.totalReceivable(mode);
    final payableTotal = controller.totalPayable(mode);
    final allDues = controller.duesForMode(mode);
    final filteredDues = switch (_dueFilter) {
      _DueFilter.all => allDues.where((d) => !d.isSettled).toList(),
      _DueFilter.receivable => allDues
          .where((d) => !d.isSettled && d.type == DueType.receivable)
          .toList(),
      _DueFilter.payable => allDues
          .where((d) => !d.isSettled && d.type == DueType.payable)
          .toList(),
      _DueFilter.settled => allDues.where((d) => d.isSettled).toList(),
    };

    final goals = controller.goalsForMode(mode);
    final goalSavedTotal = controller.totalGoalSaved(mode);
    final goalTargetTotal = controller.totalGoalTarget(mode);

    return Container(
      color: sheetColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.heroGradient(isDark),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MidnightTopHeader(
                      userName: settings.userName,
                      isBengali: isBn,
                      onDarkBackground: true,
                      alertCount: controller.triggeredAlerts(mode).length,
                      onOpenAlerts: () => showAlertsSheet(
                        context,
                        controller: controller,
                        onOpenDues: () => setState(() => _sectionIndex = 0),
                      ),
                      onOpenDrawer: widget.onOpenDrawer,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Segmented Dues vs Goals Switcher
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(14),
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: Colors.white.withAlpha(24)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _HeaderSegment(
                                    label: strings.duesTitle,
                                    selected: _sectionIndex == 0,
                                    onTap: () =>
                                        setState(() => _sectionIndex = 0),
                                  ),
                                ),
                                Expanded(
                                  child: _HeaderSegment(
                                    label: strings.goalsTitle,
                                    selected: _sectionIndex == 1,
                                    onTap: () =>
                                        setState(() => _sectionIndex = 1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_sectionIndex == 0)
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryGlassTile(
                                    label: strings.receivableLabel,
                                    amount: AppFormatters.formatCurrency(
                                      receivableTotal,
                                      symbol: settings.currencySymbol,
                                    ),
                                    accentColor: AppColors.incomeOnDark,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SummaryGlassTile(
                                    label: strings.payableLabel,
                                    amount: AppFormatters.formatCurrency(
                                      payableTotal,
                                      symbol: settings.currencySymbol,
                                    ),
                                    accentColor: AppColors.expenseOnDark,
                                  ),
                                ),
                              ],
                            )
                          else
                            _SummaryGlassTile(
                              label:
                                  '${strings.totalSavedLabel} · ${strings.modeLabel(mode)}',
                              amount:
                                  '${AppFormatters.formatCurrency(goalSavedTotal, symbol: settings.currencySymbol)} / ${AppFormatters.formatCurrency(goalTargetTotal, symbol: settings.currencySymbol)}',
                              accentColor: AppColors.sageAqua,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    WaveTransition(bottomColor: sheetColor, height: 54),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (_sectionIndex == 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: strings.all,
                                selected: _dueFilter == _DueFilter.all,
                                onTap: () =>
                                    setState(() => _dueFilter = _DueFilter.all),
                              ),
                              _buildFilterChip(
                                label: strings.receivableLabel,
                                selected: _dueFilter == _DueFilter.receivable,
                                onTap: () => setState(
                                    () => _dueFilter = _DueFilter.receivable),
                              ),
                              _buildFilterChip(
                                label: strings.payableLabel,
                                selected: _dueFilter == _DueFilter.payable,
                                onTap: () => setState(
                                    () => _dueFilter = _DueFilter.payable),
                              ),
                              _buildFilterChip(
                                label: strings.settledLabel,
                                selected: _dueFilter == _DueFilter.settled,
                                onTap: () => setState(
                                    () => _dueFilter = _DueFilter.settled),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => _openAddDueSheet(context, mode),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(strings.addDue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (filteredDues.isEmpty)
                    MinimalCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.handshake_outlined,
                            size: 34,
                            color: scheme.primary.withAlpha(180),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.noDuesTitle,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.noDuesSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onSurface.withAlpha(150),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredDues.map((due) {
                      final isReceivable = due.type == DueType.receivable;
                      final typeColor = isReceivable
                          ? (isDark ? AppColors.incomeOnDark : AppColors.income)
                          : (isDark
                              ? AppColors.expenseOnDark
                              : AppColors.expense);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MinimalCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: typeColor.withAlpha(24),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isReceivable
                                          ? strings.receivableLabel
                                          : strings.payableLabel,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: typeColor,
                                      ),
                                    ),
                                  ),
                                  if (due.dueDate != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      AppFormatters.formatDate(
                                        due.dueDate!,
                                        settings.language,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: scheme.onSurface.withAlpha(145),
                                      ),
                                    ),
                                    if (!due.isSettled &&
                                        due.type == DueType.payable &&
                                        (controller.daysUntilDue(due) ?? 99) <=
                                            3) ...[
                                      const SizedBox(width: 6),
                                      Builder(
                                        builder: (_) {
                                          final days =
                                              controller.daysUntilDue(due)!;
                                          final label = days < 0
                                              ? (isBn ? 'মেয়াদ উত্তীর্ণ' : 'Overdue')
                                              : days == 0
                                                  ? (isBn ? 'আজ' : 'Today')
                                                  : (isBn
                                                      ? '$days দিন বাকি'
                                                      : '${days}d left');
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  AppColors.expense.withAlpha(24),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              label,
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.expense,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ],
                                  const Spacer(),
                                  Text(
                                    AppFormatters.formatCurrency(
                                      due.amount,
                                      symbol: settings.currencySymbol,
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: due.isSettled
                                          ? scheme.onSurface.withAlpha(140)
                                          : typeColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          due.personName,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (due.note.trim().isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            due.note,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: scheme.onSurface
                                                  .withAlpha(150),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (!due.isSettled)
                                    OutlinedButton(
                                      onPressed: () =>
                                          _openSettleDialog(context, due),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                      ),
                                      child: Text(
                                        strings.settleDue,
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        strings.settledLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              scheme.onSurface.withAlpha(165),
                                        ),
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: () =>
                                        controller.deleteDue(due.id),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: scheme.onSurface.withAlpha(135),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ] else ...[
                  Row(
                    children: [
                      Text(
                        strings.goalsTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => _openAddGoalSheet(context, mode),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(strings.addGoal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (goals.isEmpty)
                    MinimalCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.flag_outlined,
                            size: 34,
                            color: scheme.primary.withAlpha(180),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.noGoalsTitle,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.noGoalsSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onSurface.withAlpha(150),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...goals.map((goal) {
                      final pct = (goal.progress * 100).round();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MinimalCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      goal.title,
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (goal.isCompleted)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.income.withAlpha(24),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        strings.goalCompleted,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.income,
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      '$pct%',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.indigoGlow,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              if (goal.note.trim().isNotEmpty ||
                                  goal.targetDate != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    if (goal.targetDate != null)
                                      AppFormatters.formatDate(
                                        goal.targetDate!,
                                        settings.language,
                                      ),
                                    if (goal.note.trim().isNotEmpty) goal.note,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: scheme.onSurface.withAlpha(145),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: goal.progress,
                                  minHeight: 8,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    goal.isCompleted
                                        ? AppColors.income
                                        : AppColors.indigoGlow,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${AppFormatters.formatCurrency(goal.savedAmount, symbol: settings.currencySymbol)} / ${AppFormatters.formatCurrency(goal.targetAmount, symbol: settings.currencySymbol)}',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.onSurface.withAlpha(190),
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!goal.isCompleted)
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _openDepositDialog(context, goal),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                      ),
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        strings.addFunds,
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: () =>
                                        controller.deleteGoal(goal.id),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: scheme.onSurface.withAlpha(135),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => onTap(),
      ),
    );
  }

  Future<void> _openAddDueSheet(BuildContext context, FinanceMode mode) async {
    final due = await showModalBottomSheet<DueItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddDueSheet(
        mode: mode,
        settings: widget.controller.settings,
      ),
    );
    if (due != null) {
      await widget.controller.addDue(due);
    }
  }

  Future<void> _openSettleDialog(BuildContext context, DueItem due) async {
    final strings = AppStrings(widget.controller.settings.isBengali);
    final isBn = widget.controller.settings.isBengali;
    var recordLedger = true;
    var method = PaymentMethod.cash;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(strings.settleConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${due.personName} · ${AppFormatters.formatCurrency(due.amount, symbol: widget.controller.settings.currencySymbol)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      strings.recordInLedger,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    value: recordLedger,
                    onChanged: (v) => setDialogState(() => recordLedger = v),
                  ),
                  if (recordLedger) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<PaymentMethod>(
                      initialValue: method,
                      decoration: InputDecoration(
                        labelText: strings.paymentMethodLabel,
                      ),
                      items: PaymentMethod.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.label(isBn)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => method = v);
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text(strings.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    widget.controller.settleDue(
                      due.id,
                      recordTransaction: recordLedger,
                      paymentMethod: method,
                    );
                    Navigator.of(dialogCtx).pop();
                  },
                  child: Text(strings.confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openAddGoalSheet(BuildContext context, FinanceMode mode) async {
    final goal = await showModalBottomSheet<SavingsGoal>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddGoalSheet(
        mode: mode,
        settings: widget.controller.settings,
      ),
    );
    if (goal != null) {
      await widget.controller.addGoal(goal);
    }
  }

  Future<void> _openDepositDialog(
    BuildContext context,
    SavingsGoal goal,
  ) async {
    final strings = AppStrings(widget.controller.settings.isBengali);
    final symbol = widget.controller.settings.currencySymbol;
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _DepositGoalDialog(
        goalTitle: goal.title,
        symbol: symbol,
        strings: strings,
      ),
    );
    if (amount != null && amount > 0) {
      await widget.controller.depositToGoal(goal.id, amount);
    }
  }
}

class _AddDueSheet extends StatefulWidget {
  const _AddDueSheet({
    required this.mode,
    required this.settings,
  });

  final FinanceMode mode;
  final AppSettings settings;

  @override
  State<_AddDueSheet> createState() => _AddDueSheetState();
}

class _AddDueSheetState extends State<_AddDueSheet> {
  final _formKey = GlobalKey<FormState>();
  final _personCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DueType _dueType = DueType.receivable;
  DateTime? _dueDate;

  @override
  void dispose() {
    _personCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.settings.isBengali);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.addDue,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<DueType>(
              segments: [
                ButtonSegment(
                  value: DueType.receivable,
                  label: Text(strings.receivableLabel),
                ),
                ButtonSegment(
                  value: DueType.payable,
                  label: Text(strings.payableLabel),
                ),
              ],
              selected: {_dueType},
              onSelectionChanged: (values) =>
                  setState(() => _dueType = values.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _personCtrl,
              decoration: InputDecoration(
                labelText: strings.personNameLabel,
                hintText: strings.personNameHint,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? strings.emptyTitleError
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: strings.amountLabel,
                prefixText: '${widget.settings.currencySymbol} ',
              ),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return strings.invalidAmount;
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null && mounted) {
                  setState(() => _dueDate = picked);
                }
              },
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text(
                _dueDate == null
                    ? strings.dueDateOptional
                    : AppFormatters.formatDate(
                        _dueDate!,
                        widget.settings.language,
                      ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteCtrl,
              decoration: InputDecoration(labelText: strings.noteLabel),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final amount = double.parse(_amountCtrl.text.trim());
                Navigator.of(context).pop(
                  DueItem(
                    id: 'due_${DateTime.now().microsecondsSinceEpoch}',
                    mode: widget.mode,
                    type: _dueType,
                    personName: _personCtrl.text.trim(),
                    amount: amount,
                    createdAt: DateTime.now(),
                    dueDate: _dueDate,
                    note: _noteCtrl.text.trim(),
                  ),
                );
              },
              child: Text(strings.saveEntry),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddGoalSheet extends StatefulWidget {
  const _AddGoalSheet({
    required this.mode,
    required this.settings,
  });

  final FinanceMode mode;
  final AppSettings settings;

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _savedCtrl = TextEditingController(text: '0');
  final _noteCtrl = TextEditingController();
  DateTime? _targetDate;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.settings.isBengali);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.addGoal,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: strings.goalTitleLabel,
                hintText: strings.goalTitleHint,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? strings.emptyTitleError
                  : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _targetCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: strings.targetAmountLabel,
                      prefixText: '${widget.settings.currencySymbol} ',
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return strings.invalidAmount;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _savedCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: strings.savedAmountLabel,
                      prefixText: '${widget.settings.currencySymbol} ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _targetDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null && mounted) {
                  setState(() => _targetDate = picked);
                }
              },
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text(
                _targetDate == null
                    ? strings.targetDateOptional
                    : AppFormatters.formatDate(
                        _targetDate!,
                        widget.settings.language,
                      ),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteCtrl,
              decoration: InputDecoration(labelText: strings.noteLabel),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final target = double.parse(_targetCtrl.text.trim());
                final saved = double.tryParse(_savedCtrl.text.trim()) ?? 0;
                Navigator.of(context).pop(
                  SavingsGoal(
                    id: 'goal_${DateTime.now().microsecondsSinceEpoch}',
                    mode: widget.mode,
                    title: _titleCtrl.text.trim(),
                    targetAmount: target,
                    savedAmount: saved < 0 ? 0 : saved,
                    createdAt: DateTime.now(),
                    targetDate: _targetDate,
                    note: _noteCtrl.text.trim(),
                  ),
                );
              },
              child: Text(strings.saveEntry),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepositGoalDialog extends StatefulWidget {
  const _DepositGoalDialog({
    required this.goalTitle,
    required this.symbol,
    required this.strings,
  });

  final String goalTitle;
  final String symbol;
  final AppStrings strings;

  @override
  State<_DepositGoalDialog> createState() => _DepositGoalDialogState();
}

class _DepositGoalDialogState extends State<_DepositGoalDialog> {
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.strings.addFunds} · ${widget.goalTitle}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
              labelText: widget.strings.amountLabel,
              prefixText: '${widget.symbol} ',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [500, 1000, 5000].map((preset) {
              return ActionChip(
                label: Text('+${widget.symbol}$preset'),
                onPressed: () {
                  _amountCtrl.text = preset.toString();
                },
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final val = double.tryParse(_amountCtrl.text.trim());
            Navigator.of(context).pop(val);
          },
          child: Text(widget.strings.confirm),
        ),
      ],
    );
  }
}

class _HeaderSegment extends StatelessWidget {
  const _HeaderSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.sageAqua : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? AppColors.lightText
                : Colors.white.withAlpha(185),
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SummaryGlassTile extends StatelessWidget {
  const _SummaryGlassTile({
    required this.label,
    required this.amount,
    required this.accentColor,
  });

  final String label;
  final String amount;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withAlpha(170),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accentColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
