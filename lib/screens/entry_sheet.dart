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
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TransactionEntrySheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _TransactionEntrySheet extends StatefulWidget {
  const _TransactionEntrySheet({
    required this.controller,
    this.existing,
  });

  final FinanceController controller;
  final TransactionItem? existing;

  @override
  State<_TransactionEntrySheet> createState() => _TransactionEntrySheetState();
}

class _TransactionEntrySheetState extends State<_TransactionEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _counterpartyCtrl;
  late final TextEditingController _noteCtrl;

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
    _type = existing?.type ?? TransactionType.expense;
    _paymentMethod = existing?.paymentMethod ?? PaymentMethod.cash;
    _date = existing?.date ?? DateTime.now();

    final available = AppCategories.forModeAndType(_mode, _type);
    _categoryId = existing?.categoryId ?? available.first.id;
    if (!available.any((c) => c.id == _categoryId)) {
      _categoryId = available.first.id;
    }

    _amountCtrl = TextEditingController(
      text: existing != null
          ? (existing.amount == existing.amount.roundToDouble()
              ? existing.amount.toStringAsFixed(0)
              : existing.amount.toStringAsFixed(2))
          : '',
    );
    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _counterpartyCtrl =
        TextEditingController(text: existing?.counterparty ?? '');
    _noteCtrl = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _counterpartyCtrl.dispose();
    _noteCtrl.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountCtrl.text.trim());
    final selectedCategory = AppCategories.byId(_categoryId, _mode, _type);
    final rawTitle = _titleCtrl.text.trim();
    final title = rawTitle.isNotEmpty
        ? rawTitle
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
      note: _noteCtrl.text.trim(),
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
    final categories = AppCategories.forModeAndType(_mode, _type);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withAlpha(60),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing
                          ? strings.editTransactionTitle
                          : strings.addTransactionTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      strings.modeLabel(_mode),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: _delete,
                      tooltip: strings.deleteEntry,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.expense,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Expense / Income Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: scheme.outline),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TypePill(
                        label: strings.expense,
                        selected: _type == TransactionType.expense,
                        activeColor: AppColors.expense,
                        onTap: () => _onTypeChanged(TransactionType.expense),
                      ),
                    ),
                    Expanded(
                      child: _TypePill(
                        label: strings.income,
                        selected: _type == TransactionType.income,
                        activeColor: AppColors.income,
                        onTap: () => _onTypeChanged(TransactionType.income),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Amount Input
              TextFormField(
                controller: _amountCtrl,
                autofocus: !_isEditing,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: '${strings.amountLabel} (${settings.currencySymbol})',
                  prefixText: '${settings.currencySymbol} ',
                  prefixStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _type == TransactionType.expense
                        ? AppColors.expense
                        : AppColors.income,
                  ),
                ),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return strings.invalidAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // Quick amount chips
              Wrap(
                spacing: 8,
                children: [100.0, 500.0, 1000.0, 5000.0].map((preset) {
                  return ActionChip(
                    label: Text(
                      '+${AppFormatters.formatNumber(preset)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _addPresetAmount(preset),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Title Input
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.titleLabel,
                  hintText: strings.titleHint,
                ),
              ),
              const SizedBox(height: 16),

              // Category Chips
              Text(
                strings.categoryLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface.withAlpha(180),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final selected = cat.id == _categoryId;
                  return ChoiceChip(
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected ? Colors.white : cat.color,
                    ),
                    label: Text(cat.localizedName(isBn)),
                    selected: selected,
                    selectedColor: scheme.primary,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      color: selected ? Colors.white : scheme.onSurface,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _categoryId = cat.id);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Payment Method & Date Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<PaymentMethod>(
                      initialValue: _paymentMethod,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.paymentMethodLabel,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      items: PaymentMethod.values.map((method) {
                        return DropdownMenuItem(
                          value: method,
                          child: Text(
                            method.label(isBn),
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _paymentMethod = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: strings.dateLabel,
                          suffixIcon: const Icon(
                            Icons.calendar_month_outlined,
                            size: 18,
                          ),
                        ),
                        child: Text(
                          AppFormatters.formatDate(_date, settings.language),
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_mode == FinanceMode.business) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _counterpartyCtrl,
                  decoration: InputDecoration(
                    labelText: strings.counterpartyLabel,
                  ),
                ),
              ],

              const SizedBox(height: 14),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(
                    _isEditing ? strings.updateEntry : strings.saveEntry,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({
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
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : scheme.onSurface.withAlpha(180),
            ),
          ),
        ),
      ),
    );
  }
}
