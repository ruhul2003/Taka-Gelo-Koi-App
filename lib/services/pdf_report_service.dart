import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/formatters.dart';
import '../models/category_item.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';

class PdfReportService {
  PdfReportService._();

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String monthName(int month) =>
      _monthNames[(month - 1).clamp(0, 11)];

  static String _currencyCode(String symbol) {
    return switch (symbol.trim()) {
      '৳' => 'BDT',
      '\$' => 'USD',
      '€' => 'EUR',
      '£' => 'GBP',
      '₹' => 'INR',
      _ => _asciiSafe(symbol, fallback: 'BDT'),
    };
  }

  static String _formatAmount(double value, String currencyCode,
      {bool showSign = false, bool isExpense = false}) {
    final abs = AppFormatters.formatNumber(value.abs(), decimals: 0);
    if (showSign) {
      return '${isExpense ? '-' : '+'}$currencyCode $abs';
    }
    return '${value < 0 ? '-' : ''}$currencyCode $abs';
  }

  /// Strips characters outside printable ASCII so built-in Helvetica never
  /// renders missing-glyph tofu boxes.
  static String _asciiSafe(String input, {String fallback = '-'}) {
    final cleaned = input.replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();
    return cleaned.isEmpty ? fallback : cleaned;
  }

  static String _modeTitle(FinanceMode? mode) {
    if (mode == null) return 'All Modes (Daily, Business, Study)';
    return switch (mode) {
      FinanceMode.daily => 'Daily',
      FinanceMode.business => 'Business',
      FinanceMode.study => 'Study',
    };
  }

  static String _paymentLabel(PaymentMethod method) => method.label(false);

  static String buildFilename({
    required int year,
    int? month,
    FinanceMode? mode,
  }) {
    final scope = mode == null ? 'all_modes' : mode.key;
    final period = month != null
        ? '${year}_${month.toString().padLeft(2, '0')}'
        : '$year';
    return 'taka_gelo_koi_${scope}_$period.pdf';
  }

  static Future<Uint8List> generateReport({
    required List<TransactionItem> transactions,
    required int year,
    int? month,
    FinanceMode? mode,
    required String userName,
    required String currencySymbol,
    double openingBalance = 0,
  }) async {
    final doc = pw.Document(
      title: 'Taka Gelo Koi Finance Report',
      author: _asciiSafe(userName, fallback: 'Taka Gelo Koi User'),
    );

    final code = _currencyCode(currencySymbol);
    final periodTitle = month != null ? '${monthName(month)} $year' : 'Year $year';
    final scopeTitle = _modeTitle(mode);

    final totalIncome = transactions
        .where((e) => e.type == TransactionType.income)
        .fold(0.0, (sum, e) => sum + e.amount);
    final totalExpense = transactions
        .where((e) => e.type == TransactionType.expense)
        .fold(0.0, (sum, e) => sum + e.amount);
    final netPeriod = totalIncome - totalExpense;

    // Category expense breakdown
    final expByCat = <String, ({String label, double total, int count})>{};
    for (final tx in transactions.where((t) => t.type == TransactionType.expense)) {
      final cat = AppCategories.byId(tx.categoryId, tx.mode, tx.type);
      final key = '${tx.mode.key}_${cat.id}';
      final prev = expByCat[key];
      expByCat[key] = (
        label: mode == null ? '${cat.nameEn} (${_modeTitle(tx.mode)})' : cat.nameEn,
        total: (prev?.total ?? 0) + tx.amount,
        count: (prev?.count ?? 0) + 1,
      );
    }
    final categoryRows = expByCat.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    // Monthly breakdown (for Year-wise report)
    final monthlyRows = <({int m, double inc, double exp, int count})>[];
    if (month == null) {
      for (var m = 1; m <= 12; m++) {
        final mTx = transactions.where((t) => t.date.month == m).toList();
        if (mTx.isEmpty) continue;
        final inc = mTx
            .where((t) => t.type == TransactionType.income)
            .fold(0.0, (s, t) => s + t.amount);
        final exp = mTx
            .where((t) => t.type == TransactionType.expense)
            .fold(0.0, (s, t) => s + t.amount);
        monthlyRows.add((m: m, inc: inc, exp: exp, count: mTx.length));
      }
    }

    final headerColor = PdfColor.fromHex('#0B253C');
    final accentColor = PdfColor.fromHex('#0D9488');
    final lightBg = PdfColor.fromHex('#F4F7FA');
    final borderColor = PdfColor.fromHex('#CBD8E6');
    final incomeColor = PdfColor.fromHex('#059669');
    final expenseColor = PdfColor.fromHex('#E11D48');

    final now = DateTime.now();
    final generatedDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: borderColor, width: 0.6)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Taka Gelo Koi • Generated on $generatedDate',
                style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600),
              ),
            ],
          ),
        ),
        build: (context) => [
          // Top Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: headerColor,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TAKA GELO KOI',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#2DD4BF'),
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.4,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      month != null ? 'Monthly Finance Report' : 'Annual Finance Report',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 19,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Period: $periodTitle  |  Scope: $scopeTitle',
                      style: const pw.TextStyle(
                        color: PdfColors.grey300,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      _asciiSafe(userName, fallback: 'Account Holder'),
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Entries: ${transactions.length}',
                      style: const pw.TextStyle(
                        color: PdfColors.grey300,
                        fontSize: 9.5,
                      ),
                    ),
                    if (openingBalance != 0)
                      pw.Text(
                        'Active Opening: ${_formatAmount(openingBalance, code)}',
                        style: const pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 9,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // KPI Summary Boxes
          pw.Row(
            children: [
              pw.Expanded(
                child: _kpiCard(
                  label: 'Total Income',
                  value: _formatAmount(totalIncome, code),
                  color: incomeColor,
                  bg: lightBg,
                  border: borderColor,
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _kpiCard(
                  label: 'Total Expense',
                  value: _formatAmount(totalExpense, code),
                  color: expenseColor,
                  bg: lightBg,
                  border: borderColor,
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _kpiCard(
                  label: 'Net Balance',
                  value: _formatAmount(netPeriod, code),
                  color: netPeriod < 0 ? expenseColor : accentColor,
                  bg: lightBg,
                  border: borderColor,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),

          // Monthly Breakdown Table for Year-wise Report
          if (month == null && monthlyRows.isNotEmpty) ...[
            pw.Text(
              'Month-by-Month Summary ($year)',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: headerColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: borderColor, width: 0.6),
              headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9.5,
              ),
              headerDecoration: pw.BoxDecoration(color: headerColor),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
              },
              headers: ['Month', 'Entries', 'Income', 'Expense', 'Net'],
              data: monthlyRows.map((row) {
                final net = row.inc - row.exp;
                return [
                  monthName(row.m),
                  '${row.count}',
                  _formatAmount(row.inc, code),
                  _formatAmount(row.exp, code),
                  _formatAmount(net, code),
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 18),
          ],

          // Category Breakdown
          if (categoryRows.isNotEmpty) ...[
            pw.Text(
              'Expense Breakdown by Category',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: headerColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: borderColor, width: 0.6),
              headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9.5,
              ),
              headerDecoration: pw.BoxDecoration(color: accentColor),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              headers: ['Category', 'Entries', 'Share', 'Amount'],
              data: categoryRows.map((row) {
                final share = totalExpense > 0
                    ? '${((row.total / totalExpense) * 100).toStringAsFixed(1)}%'
                    : '0.0%';
                return [
                  row.label,
                  '${row.count}',
                  share,
                  _formatAmount(row.total, code),
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 18),
          ],

          // Transactions Table
          pw.Text(
            'Transactions ($periodTitle)',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: headerColor,
            ),
          ),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: lightBg,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: borderColor, width: 0.6),
              ),
              child: pw.Text(
                'No transactions recorded for this period.',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9,
              ),
              headerDecoration: pw.BoxDecoration(color: headerColor),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerRight,
              },
              headers: ['Date', 'Title', 'Category', 'Method', 'Amount'],
              data: transactions.map((tx) {
                final cat = AppCategories.byId(tx.categoryId, tx.mode, tx.type);
                final isExp = tx.type == TransactionType.expense;
                final dateStr =
                    '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
                final title = _asciiSafe(tx.title, fallback: cat.nameEn);
                return [
                  dateStr,
                  mode == null ? '$title (${_modeTitle(tx.mode)})' : title,
                  cat.nameEn,
                  _paymentLabel(tx.paymentMethod),
                  _formatAmount(tx.amount, code, showSign: true, isExpense: isExp),
                ];
              }).toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _kpiCard({
    required String label,
    required String value,
    required PdfColor color,
    required PdfColor bg,
    required PdfColor border,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(11),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: border, width: 0.7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
