import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:budget_master/core/services/currency_helper.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class PdfExportService {
  static Future<void> generateAndPrintReport(
    BudgetModel budget, {
    DateTime? selectedMonth,
  }) async {
    final pdf = pw.Document();
    final month = selectedMonth ?? DateTime.now();
    final monthTransactions = budget.transactionsForMonth(month)
      ..sort((a, b) => b.date.compareTo(a.date));
    final monthSpent = budget.spentForMonth(month);
    final monthIncome = budget.incomeForMonth(month);
    final monthNet = monthIncome - monthSpent;
    final checkIn = budget.checkInForMonth(month);

    final currencyCode = budget.currencyCode;
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final periodLabel = DateFormat('MMMM yyyy').format(month);

    String fmt(double v) =>
        CurrencyHelper.format(v, currencyCode: currencyCode);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'BUDGET MASTER STATEMENT',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Period: $periodLabel  |  Generated: ${dateFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  currencyCode,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.teal700,
                  ),
                ),
              ],
            ),
            pw.Divider(height: 24, thickness: 1, color: PdfColors.teal200),
            pw.SizedBox(height: 12),

            // Summary Row
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryBox(
                  'Month Funds',
                  fmt(budget.availableFundsForMonth(month)),
                  PdfColors.blue100,
                  PdfColors.blue900,
                ),
                _buildSummaryBox(
                  'Income',
                  fmt(monthIncome),
                  PdfColors.green100,
                  PdfColors.green900,
                ),
                _buildSummaryBox(
                  'Expenses',
                  fmt(monthSpent),
                  PdfColors.red100,
                  PdfColors.red900,
                ),
                _buildSummaryBox(
                  'Net Balance',
                  fmt(monthNet),
                  monthNet >= 0 ? PdfColors.teal100 : PdfColors.orange100,
                  monthNet >= 0 ? PdfColors.teal900 : PdfColors.orange900,
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // Monthly Check-In Summary (if set)
            if (checkIn != null &&
                (checkIn.hasStartingBalance ||
                    checkIn.hasTargetGoal ||
                    checkIn.hasEndingBalance)) ...[
              pw.Text(
                'Monthly Wealth Check-In ($periodLabel)',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: [
                  'Start Balance',
                  'Desired End Goal',
                  'Actual / Est. Balance',
                  'Combined Net Worth',
                ],
                data: [
                  [
                    checkIn.startingAmount != null
                        ? '${fmt(checkIn.startingAmount!)}${checkIn.startDate != null ? ' (${DateFormat('MMM d').format(checkIn.startDate!)})' : ''}'
                        : '-',
                    checkIn.targetEndAmount != null
                        ? fmt(checkIn.targetEndAmount!)
                        : '-',
                    '${fmt(budget.currentMonthBalance(month))}${checkIn.hasEndingBalance && checkIn.endDate != null ? ' (${DateFormat('MMM d').format(checkIn.endDate!)})' : ' (Est.)'}',
                    fmt(budget.totalNetWorthForMonth(month)),
                  ]
                ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.teal800),
                cellHeight: 24,
              ),
              pw.SizedBox(height: 20),
            ],

            // Valuable Assets Table
            if (budget.assets.isNotEmpty) ...[
              pw.Text(
                'Valuable Assets Portfolio (${budget.assets.length}) — Total: ${fmt(budget.totalAssetsValue)}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.amber900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Asset', 'Type', 'Qty', 'Unit Price', 'Total Value'],
                data: budget.assets.map((a) {
                  return [
                    a.name,
                    a.assetType,
                    '${a.quantity} ${a.unit}',
                    fmt(a.unitPrice),
                    fmt(a.totalValue),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.amber800),
                cellHeight: 24,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
            ],

            // Category Breakdown
            if (budget.categories.isNotEmpty) ...[
              pw.Text(
                'Category Breakdown ($periodLabel)',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Category', 'Monthly Limit', 'Spent', 'Remaining'],
                data: budget.categories
                    .where((c) => !c.isIncomeCategory)
                    .map((c) {
                  final spent = budget.categorySpentForMonth(c.name, month);
                  final remaining = c.totalAmount - spent;
                  return [
                    c.name,
                    c.totalAmount > 0 ? fmt(c.totalAmount) : '-',
                    fmt(spent),
                    c.totalAmount > 0 ? fmt(remaining) : '-',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.teal700),
                cellHeight: 24,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
            ],

            // Savings Goals Table
            if (budget.savingsGoals.isNotEmpty) ...[
              pw.Text(
                'Savings Goals (${budget.savingsGoals.length})',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Goal', 'Saved', 'Target', 'Progress'],
                data: budget.savingsGoals.map((g) {
                  return [
                    g.name,
                    fmt(g.savedAmount),
                    fmt(g.targetAmount),
                    '${(g.progress * 100).round()}%',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.indigo700),
                cellHeight: 24,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
            ],

            // Debts & IOUs Table
            if (budget.debts.isNotEmpty) ...[
              pw.Text(
                'Debts & IOUs (${budget.debts.length}) — Owed to Me: ${fmt(budget.totalOwedToMe)} | I Owe: ${fmt(budget.totalIOwe)}',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Person', 'Type', 'Total', 'Paid', 'Remaining'],
                data: budget.debts.map((d) {
                  return [
                    d.personName,
                    d.isOwedToMe ? 'Owed to Me' : 'I Owe',
                    fmt(d.amount),
                    fmt(d.paidAmount),
                    d.isSettled ? 'Settled' : fmt(d.remainingAmount),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.blueGrey800),
                cellHeight: 24,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
            ],

            // Transactions Table
            pw.Text(
              'Transactions Log (${monthTransactions.length})',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.teal900,
              ),
            ),
            pw.SizedBox(height: 8),
            if (monthTransactions.isEmpty)
              pw.Text(
                'No transactions recorded for $periodLabel.',
                style: const pw.TextStyle(color: PdfColors.grey600),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: ['Date', 'Category', 'Method', 'Note', 'Amount'],
                data: monthTransactions.map((t) {
                  return [
                    DateFormat('yyyy-MM-dd').format(t.date),
                    t.categoryName,
                    t.paymentMethod,
                    t.note ?? '-',
                    CurrencyHelper.format(
                      t.isIncome ? t.amount : -t.amount,
                      currencyCode: currencyCode,
                      showSign: true,
                    ),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.teal700),
                cellHeight: 22,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.center,
                  3: pw.Alignment.centerLeft,
                  4: pw.Alignment.centerRight,
                },
              ),
          ];
        },
      ),
    );

    final Uint8List pdfBytes = await pdf.save();
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'Budget_Master_${DateFormat('yyyyMM').format(month)}.pdf',
    );
  }

  static pw.Widget _buildSummaryBox(
    String title,
    String value,
    PdfColor bgColor,
    PdfColor textColor,
  ) {
    return pw.Container(
      width: 115,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 9, color: textColor),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
