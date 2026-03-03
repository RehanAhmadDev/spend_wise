import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../models/transaction.dart';

class PdfService {
  static Future<void> generateAndPrintPdf(List<AppTransaction> transactions) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // PDF Header
              pw.Text("SpendWise - Monthly Report", style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.Text("Your complete transaction history.", style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
              pw.SizedBox(height: 30),

              // Transactions Table
              transactions.isEmpty
                  ? pw.Text("No transactions found yet.", style: const pw.TextStyle(fontSize: 16, color: PdfColors.redAccent))
                  : pw.Table.fromTextArray(
                context: context,
                headers: ['Date', 'Title', 'Category', 'Type', 'Amount'],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
                data: transactions.map((tx) => [
                  tx.date,
                  tx.title,
                  tx.category,
                  tx.type,
                  "${tx.type == 'Income' ? '+' : '-'} Rs. ${tx.amount.toStringAsFixed(0)}"
                ]).toList(),
              ),
            ],
          );
        },
      ),
    );

    // 1. PDF ke Bytes generate karein
    final bytes = await pdf.save();

    // 2. Mobile ki local storage (Documents directory) ka path lein
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/SpendWise_Report.pdf');

    // 3. File ko physically memory mein save karein
    await file.writeAsBytes(bytes);

    // 4. PDF Player mein us file ko direct open karein!
    await OpenFilex.open(file.path);
  }
}