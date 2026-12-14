import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../services/pdf_report_service.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';

Future<void> showPdfReportSheet(
  BuildContext context, {
  required FinanceController controller,
  bool initialAllModes = false,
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
    builder: (_) => _PdfReportSheet(
      controller: controller,
      initialAllModes: initialAllModes,
    ),
  );
}

class _PdfReportSheet extends StatefulWidget {
  const _PdfReportSheet({
    required this.controller,
    required this.initialAllModes,
  });

  final FinanceController controller;
  final bool initialAllModes;

  @override
  State<_PdfReportSheet> createState() => _PdfReportSheetState();
}

class _PdfReportSheetState extends State<_PdfReportSheet> {
  bool _isYearly = false;
  late bool _allModes;
  late int _selectedYear;
  late int _selectedMonth;
  bool _busy = false;

  static const _shortMonthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _shortMonthsBn = [
    'জানু',
    'ফেব্রু',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টে',
    'অক্টো',
    'নভে',
    'ডিসে',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _allModes = widget.initialAllModes;
    _selectedYear = now.year;
    _selectedMonth = now.month;
  }

  Future<void> _export({required bool share}) async {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    final controller = widget.controller;
    final settings = controller.settings;
    final modeScope = _allModes ? null : controller.activeMode;
    final monthArg = _isYearly ? null : _selectedMonth;

    try {
      final txs = controller.transactionsForReport(
        year: _selectedYear,
        month: monthArg,
        mode: modeScope,
      );
      final opening = modeScope == null
          ? FinanceMode.values
              .fold(0.0, (s, m) => s + settings.openingBalanceFor(m))
          : settings.openingBalanceFor(modeScope);

      final bytes = await PdfReportService.generateReport(
        transactions: txs,
        year: _selectedYear,
        month: monthArg,
        mode: modeScope,
        userName: settings.userName,
        currencySymbol: settings.currencySymbol,
        openingBalance: opening,
      );

      final filename = PdfReportService.buildFilename(
        year: _selectedYear,
        month: monthArg,
        mode: modeScope,
      );

      if (share) {
        await Printing.sharePdf(bytes: bytes, filename: filename);
      } else {
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: filename,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final years = controller.availableReportYears();
    if (!years.contains(_selectedYear)) {
      years.add(_selectedYear);
      years.sort((a, b) => b.compareTo(a));
    }

    final modeScope = _allModes ? null : controller.activeMode;
    final previewTx = controller.transactionsForReport(
      year: _selectedYear,
      month: _isYearly ? null : _selectedMonth,
      mode: modeScope,
    );
    final inc = previewTx
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final exp = previewTx
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    final net = inc - exp;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                    Icons.picture_as_pdf_rounded,
                    color: scheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strings.pdfReportTitle,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Monthly vs Yearly toggle
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.calendar_view_month_rounded, size: 17),
                  label: Text(strings.monthlyReport),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                  label: Text(strings.yearlyReport),
                ),
              ],
              selected: {_isYearly},
              onSelectionChanged: (values) =>
                  setState(() => _isYearly = values.first),
            ),
            const SizedBox(height: 12),

            // Mode Scope toggle
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(strings.modeLabel(controller.activeMode)),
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
            const SizedBox(height: 16),

            // Year Selector
            Text(
              strings.selectYear,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface.withAlpha(165),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                itemCount: years.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final y = years[i];
                  final selected = y == _selectedYear;
                  return ChoiceChip(
                    label: Text('$y'),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedYear = y),
                  );
                },
              ),
            ),

            // Month Grid (only for Monthly mode)
            if (!_isYearly) ...[
              const SizedBox(height: 16),
              Text(
                strings.selectMonth,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface.withAlpha(165),
                ),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 38,
                ),
                itemBuilder: (_, idx) {
                  final m = idx + 1;
                  final selected = m == _selectedMonth;
                  final label = isBn ? _shortMonthsBn[idx] : _shortMonthsEn[idx];
                  return InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedMonth = m);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.outline.withAlpha(120),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? scheme.onPrimary
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 16),

            // Live Period Preview Summary
            MinimalCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isYearly
                              ? '$_selectedYear'
                              : '${PdfReportService.monthName(_selectedMonth)} $_selectedYear',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withAlpha(24),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${previewTx.length} ${isBn ? 'টি এন্ট্রি' : 'entries'}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _PreviewMetric(
                          label: strings.income,
                          value: AppFormatters.formatCurrency(
                            inc,
                            symbol: settings.currencySymbol,
                          ),
                          color: isDark
                              ? AppColors.incomeOnDark
                              : AppColors.income,
                        ),
                      ),
                      Expanded(
                        child: _PreviewMetric(
                          label: strings.expense,
                          value: AppFormatters.formatCurrency(
                            exp,
                            symbol: settings.currencySymbol,
                          ),
                          color: isDark
                              ? AppColors.expenseOnDark
                              : AppColors.expense,
                        ),
                      ),
                      Expanded(
                        child: _PreviewMetric(
                          label: strings.balanceLabel(isBn),
                          value: AppFormatters.formatCurrency(
                            net,
                            symbol: settings.currencySymbol,
                          ),
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  if (previewTx.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      strings.noEntriesInPeriod,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withAlpha(145),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Actions: Preview/Print + Share/Save PDF
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _export(share: false),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: Text(
                      strings.previewOrPrintPdf,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('export_pdf_share_button'),
                    onPressed: _busy ? null : () => _export(share: true),
                    icon: _busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share_outlined, size: 18),
                    label: Text(
                      strings.shareOrSavePdf,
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
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  const _PreviewMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: scheme.onSurface.withAlpha(150),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

extension on AppStrings {
  String balanceLabel(bool isBn) => isBn ? 'নিট' : 'Net';
}
