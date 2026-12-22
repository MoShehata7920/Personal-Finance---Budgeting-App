import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:budget_master/features/budget/data/models/budget_model.dart';

class PdfExportService {
  static Future<void> generateAndPrintReport(BudgetModel budget) async {
    final pdf = pw.Document();

    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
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
                        color: PdfColors.indigo900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Generated on: ${dateFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'CONFIDENTIAL',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey500,
                  ),
                ),
              ],
            ),
            pw.Divider(height: 24, thickness: 1, color: PdfColors.indigo200),
            pw.SizedBox(height: 12),

            // Financial Summary Cards
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryBox(
                  'Total Budget',
                  currencyFormat.format(budget.totalBudget),
                  PdfColors.blue100,
                  PdfColors.blue900,
                ),
                _buildSummaryBox(
                  'Total Income',
                  currencyFormat.format(budget.totalIncome),
                  PdfColors.green100,
                  PdfColors.green900,
                ),
                _buildSummaryBox(
                  'Total Spent',
                  currencyFormat.format(budget.totalSpent),
                  PdfColors.red100,
                  PdfColors.red900,
                ),
                _buildSummaryBox(
                  'Net Balance',
                  currencyFormat.format(budget.netBalance),
                  budget.netBalance >= 0 ? PdfColors.teal100 : PdfColors.orange100,
                  budget.netBalance >= 0 ? PdfColors.teal900 : PdfColors.orange900,
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Category Breakdown Table
            if (budget.categories.isNotEmpty) ...[
              pw.Text(
                'Category Breakdown',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.indigo900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Category Name', 'Allocated Budget', 'Spent Amount', 'Remaining'],
                data: budget.categories.map((c) {
                  final remaining = c.totalAmount - c.spentAmount;
                  return [
                    c.name,
                    currencyFormat.format(c.totalAmount),
                    currencyFormat.format(c.spentAmount),
                    currencyFormat.format(remaining),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo700),
                cellHeight: 25,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 24),
            ],

            // Transactions Table
            pw.Text(
              'Transactions Log (${budget.transactions.length})',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.indigo900,
              ),
            ),
            pw.SizedBox(height: 8),
            if (budget.transactions.isEmpty)
              pw.Text(
                'No transactions recorded.',
                style: const pw.TextStyle(color: PdfColors.grey600),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: ['Date', 'Category', 'Type', 'Note', 'Amount'],
                data: budget.transactions.map((t) {
                  return [
                    DateFormat('yyyy-MM-dd').format(t.date),
                    t.categoryName,
                    t.isIncome ? 'Income' : 'Expense',
                    t.note ?? '-',
                    '${t.isIncome ? '+' : '-'}${currencyFormat.format(t.amount)}',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo700),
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
      name: 'Budget_Master_Statement_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildSummaryBox(
    String title,
    String value,
    PdfColor bgColor,
    PdfColor textColor,
  ) {
    return pw.Container(
      width: 110,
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
