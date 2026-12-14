import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/category_item.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';

Future<void> showTransactionEntrySheet(
  BuildContext context, {
  required FinanceController controller,
  TransactionItem? existing,
  String? initialCategoryId,
  TransactionType? initialType,
  String? initialTitle,
  double? initialAmount,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: isDark ? AppColors.darkSurface : AppColors.lavenderSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _TransactionEntrySheet(
      controller: controller,
      existing: existing,
      initialCategoryId: initialCategoryId,
      initialType: initialType,
      initialTitle: initialTitle,
      initialAmount: initialAmount,
    ),
  );
}

class _TransactionEntrySheet extends StatefulWidget {
  const _TransactionEntrySheet({
    required this.controller,
    this.existing,
    this.initialCategoryId,
    this.initialType,
    this.initialTitle,
    this.initialAmount,
  });

  final FinanceController controller;
  final TransactionItem? existing;
  final String? initialCategoryId;
  final TransactionType? initialType;
  final String? initialTitle;
  final double? initialAmount;

  @override
  State<_TransactionEntrySheet> createState() => _TransactionEntrySheetState();
}

class _TransactionEntrySheetState extends State<_TransactionEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _counterpartyCtrl;

  late FinanceMode _mode;
  late TransactionType _type;
  late String _categoryId;
  late PaymentMethod _paymentMethod;
  late DateTime _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _mode = existing?.mode ?? widget.controller.activeMode;
    _type = existing?.type ?? widget.initialType ?? TransactionType.expense;
    _paymentMethod = existing?.paymentMethod ?? PaymentMethod.bkash;
    _date = existing?.date ?? DateTime.now();

    final available = AppCategories.forModeAndType(_mode, _type);
    _categoryId = existing?.categoryId ??
        widget.initialCategoryId ??
        available.first.id;
    if (!available.any((c) => c.id == _categoryId)) {
      _categoryId = available.first.id;
    }

    final prefillAmount = existing?.amount ?? widget.initialAmount;
    _amountCtrl = TextEditingController(
      text: prefillAmount != null
          ? (prefillAmount == prefillAmount.roundToDouble()
              ? prefillAmount.toStringAsFixed(0)
              : prefillAmount.toStringAsFixed(2))
          : '',
    );
    _amountCtrl.addListener(() => setState(() {}));
    _noteCtrl = TextEditingController(
      text: existing != null
          ? (existing.note.isNotEmpty ? existing.note : existing.title)
          : (widget.initialTitle ?? ''),
    );
    _counterpartyCtrl =
        TextEditingController(text: existing?.counterparty ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _counterpartyCtrl.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType nextType) {
    if (_type == nextType) return;
    HapticFeedback.selectionClick();
    setState(() {
      _type = nextType;
      final available = AppCategories.forModeAndType(_mode, _type);
      _categoryId = available.first.id;
    });
  }

  void _addPresetAmount(double delta) {
    HapticFeedback.lightImpact();
    final current = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final next = current + delta;
    _amountCtrl.text = next == next.roundToDouble()
        ? next.toStringAsFixed(0)
        : next.toStringAsFixed(2);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        );
      });
    }
  }

  void _setYesterday() {
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    setState(() {
      _date = DateTime(now.year, now.month, now.day - 1, now.hour, now.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountCtrl.text.trim());
    final selectedCategory = AppCategories.byId(_categoryId, _mode, _type);
    final rawNote = _noteCtrl.text.trim();
    final title = rawNote.isNotEmpty
        ? rawNote
        : selectedCategory.localizedName(widget.controller.settings.isBengali);

    final item = TransactionItem(
      id: widget.existing?.id ??
          'tx_${DateTime.now().microsecondsSinceEpoch}',
      mode: _mode,
      type: _type,
      title: title,
      amount: amount,
      categoryId: _categoryId,
      paymentMethod: _paymentMethod,
      date: _date,
      counterparty: _counterpartyCtrl.text.trim(),
      note: rawNote,
    );

    HapticFeedback.mediumImpact();
    if (_isEditing) {
      await widget.controller.updateTransaction(item);
    } else {
      await widget.controller.addTransaction(item);
    }

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    HapticFeedback.mediumImpact();
    await widget.controller.deleteTransaction(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = AppCategories.forModeAndType(_mode, _type);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final cardBg = isDark ? AppColors.darkSurfaceElevated : Colors.white;
    final subtleBg =
        isDark ? AppColors.darkBg : AppColors.paleMist;
    final enteredAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 10, 18, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withAlpha(55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Header row: Quick Entry + subtitle + Expense/Income switch + Close
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing
                              ? strings.editTransactionTitle
                              : strings.quickAdd,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          _isEditing
                              ? strings.modeLabel(_mode)
                              : (isBn ? 'নতুন লেনদেন' : 'New Transaction'),
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurface.withAlpha(145),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Compact Expense / Income segmented pill
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: subtleBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniTypeChip(
                          label: isBn ? 'ব্যয়' : 'Expense',
                          selected: _type == TransactionType.expense,
                          activeColor: AppColors.expense,
                          onTap: () => _onTypeChanged(TransactionType.expense),
                        ),
                        _MiniTypeChip(
                          label: isBn ? 'আয়' : 'Income',
                          selected: _type == TransactionType.income,
                          activeColor: AppColors.income,
                          onTap: () => _onTypeChanged(TransactionType.income),
                        ),
                      ],
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      onPressed: _delete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.expense,
                        size: 20,
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Big Centered Recessed Amount Box (matches Screen 1)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: subtleBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : Colors.white,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          settings.currencySymbol,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: _type == TransactionType.expense
                                ? scheme.onSurface
                                : AppColors.income,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IntrinsicWidth(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 90),
                            child: TextFormField(
                              controller: _amountCtrl,
                              autofocus: !_isEditing,
                              textAlign: TextAlign.center,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              decoration: const InputDecoration(
                                hintText: '0',
                                filled: false,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                              ),
                              validator: (value) {
                                final parsed =
                                    double.tryParse((value ?? '').trim());
                                if (parsed == null || parsed <= 0) {
                                  return strings.invalidAmount;
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isBn ? 'টাকার পরিমাণ লিখুন' : 'Enter Amount',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurface.withAlpha(135),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 4 Preset Amount Pills (+৳100, +৳500, +৳1,000, +৳5,000)
              Row(
                children: [100.0, 500.0, 1000.0, 5000.0].map((preset) {
                  final isLast = preset == 5000.0;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: isLast ? 0 : 8),
                      child: InkWell(
                        onTap: () => _addPresetAmount(preset),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : Colors.white,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: AppColors.lavenderShadowDark
                                          .withAlpha(140),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: Text(
                              '+${settings.currencySymbol}${AppFormatters.formatNumber(preset)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // 4 Payment Method Cards Row (Cash | bKash | Nagad | Bank / Card)
              Row(
                children: PaymentMethod.values.map((method) {
                  final selected = method == _paymentMethod;
                  final isLast = method == PaymentMethod.bankCard;
                  final badgeColor = selected
                      ? scheme.primary
                      : scheme.onSurface.withAlpha(155);
                  final iconData = switch (method) {
                    PaymentMethod.cash => Icons.account_balance_wallet_outlined,
                    PaymentMethod.bkash => Icons.send_rounded,
                    PaymentMethod.nagad => Icons.flash_on_rounded,
                    PaymentMethod.bankCard => Icons.credit_card_outlined,
                  };

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: isLast ? 0 : 8),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _paymentMethod = method);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? scheme.primary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.paleMist),
                              width: selected ? 1.6 : 1.0,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: AppColors.lavenderShadowDark
                                          .withAlpha(135),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: badgeColor.withAlpha(28),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Icon(
                                      iconData,
                                      size: 14,
                                      color: badgeColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (selected)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 15,
                                      color: scheme.primary,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                method.label(isBn),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Date Row: Today / Pick Date + Yesterday quick pill
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 17,
                              color: scheme.onSurface.withAlpha(170),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                AppFormatters.formatDate(
                                  _date,
                                  settings.language,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: scheme.onSurface.withAlpha(160),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _setYesterday,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: cardBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      isBn ? 'গতকাল' : 'Yesterday',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Category Dropdown Pill + Inline Brief Note Field
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : Colors.white,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _categoryId,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                          ),
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat.id,
                              child: Row(
                                children: [
                                  Icon(
                                    cat.icon,
                                    size: 15,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      cat.localizedName(isBn),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _categoryId = value);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: TextFormField(
                      controller: _noteCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: isBn ? 'সংক্ষিপ্ত বিবরণ...' : 'Add brief note...',
                        fillColor: cardBg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_mode == FinanceMode.business) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _counterpartyCtrl,
                  decoration: InputDecoration(
                    labelText: strings.counterpartyLabel,
                    fillColor: cardBg,
                  ),
                ),
              ],
              const SizedBox(height: 18),

              // Bottom Action Row: Cancel + Midnight Indigo Add Entry Button
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cardBg,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(strings.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: FilledButton.icon(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          size: 18),
                      label: Text(
                        _isEditing
                            ? strings.updateEntry
                            : (enteredAmount > 0
                                ? '${strings.saveEntry} · ${AppFormatters.formatCurrency(enteredAmount, symbol: settings.currencySymbol)}'
                                : strings.saveEntry),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTypeChip extends StatelessWidget {
  const _MiniTypeChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : scheme.onSurface.withAlpha(165),
          ),
        ),
      ),
    );
  }
}
