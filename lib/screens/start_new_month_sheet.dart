import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import 'pdf_report_sheet.dart';

Future<void> showStartNewMonthSheet(
  BuildContext context, {
  required FinanceController controller,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: isDark ? AppColors.darkSurface : AppColors.iceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _StartNewMonthSheet(controller: controller),
  );
}

class _StartNewMonthSheet extends StatefulWidget {
  const _StartNewMonthSheet({required this.controller});

  final FinanceController controller;

  @override
  State<_StartNewMonthSheet> createState() => _StartNewMonthSheetState();
}

class _StartNewMonthSheetState extends State<_StartNewMonthSheet> {
  bool _allModes = false;
  bool _carryForward = true;
  late final TextEditingController _budgetCtrl;

  @override
  void initState() {
    super.initState();
    final activeBudget =
        widget.controller.activeMonthlyBudget(widget.controller.activeMode);
    _budgetCtrl = TextEditingController(text: activeBudget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mode = controller.activeMode;

    final closingBalance = _allModes
        ? controller.overallCurrentBalance()
        : controller.currentBalance(mode);
    final cycleStart = settings.cycleStartFor(mode);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurface.withAlpha(45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event_repeat_rounded,
                    color: scheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.startNewMonth,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        strings.startNewMonthSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withAlpha(155),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Scope toggle (Active Mode vs All Modes)
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(strings.modeLabel(mode)),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(strings.allModesLabel),
                ),
              ],
              selected: {_allModes},
              onSelectionChanged: (values) =>
                  setState(() => _allModes = values.first),
            ),
            const SizedBox(height: 14),

            // Closing balance summary card
            MinimalCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.closingBalanceLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withAlpha(155),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppFormatters.formatCurrency(
                            closingBalance,
                            symbol: settings.currencySymbol,
                          ),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: closingBalance < 0
                                ? (isDark
                                    ? AppColors.expenseOnDark
                                    : AppColors.expense)
                                : scheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cycleStart != null && !_allModes)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withAlpha(22),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppFormatters.formatDate(cycleStart, settings.language),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Carry forward toggle
            MinimalCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _carryForward,
                onChanged: (v) => setState(() => _carryForward = v),
                title: Text(
                  strings.carryForwardBalance,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  _carryForward
                      ? AppFormatters.formatCurrency(
                          closingBalance,
                          symbol: settings.currencySymbol,
                        )
                      : AppFormatters.formatCurrency(
                          0,
                          symbol: settings.currencySymbol,
                        ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),

            if (!_allModes) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _budgetCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText:
                      '${strings.editBudget} (${strings.modeLabel(mode)})',
                  prefixText: '${settings.currencySymbol} ',
                ),
              ),
            ],
            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                showPdfReportSheet(
                  context,
                  controller: controller,
                  initialAllModes: _allModes,
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(strings.exportClosingPdfFirst),
            ),
            const SizedBox(height: 10),

            FilledButton.icon(
              key: const ValueKey('confirm_start_new_month'),
              onPressed: () async {
                HapticFeedback.mediumImpact();
                Map<FinanceMode, double>? updatedBudgets;
                if (!_allModes) {
                  final parsed = double.tryParse(_budgetCtrl.text.trim());
                  if (parsed != null && parsed >= 0) {
                    updatedBudgets = {mode: parsed};
                  }
                }
                await controller.startNewMonth(
                  allModes: _allModes,
                  carryForwardBalance: _carryForward,
                  updatedBudgets: updatedBudgets,
                );
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(content: Text(strings.newMonthStartedMsg)),
                  );
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 19),
              label: Text(strings.startNewMonth),
            ),
          ],
        ),
      ),
    );
  }
}
