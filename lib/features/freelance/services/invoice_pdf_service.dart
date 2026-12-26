import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Single billable milestone or service line item on a freelance invoice/proposal.
class InvoiceLineItem {
  final String description;
  final int quantity;
  final double unitPriceUsd;

  const InvoiceLineItem({
    required this.description,
    this.quantity = 1,
    required this.unitPriceUsd,
  });

  double get lineTotal => quantity * unitPriceUsd;
}

/// Generates clean, branded freelance Invoice & Proposal PDFs (inspired by HelloBonsai).
class FreelanceInvoicePdfService {
  static double calculateSubtotal(List<InvoiceLineItem> items) =>
      items.fold<double>(0, (acc, item) => acc + item.lineTotal);

  static double calculateTotal({
    required List<InvoiceLineItem> items,
    double taxPercent = 0,
  }) {
    final sub = calculateSubtotal(items);
    return sub + (sub * (taxPercent / 100));
  }

  static Future<Uint8List> buildInvoicePdfBytes({
    required String freelancerName,
    required String freelancerEmail,
    required String clientName,
    required String invoiceNumber,
    required List<InvoiceLineItem> items,
    double taxPercent = 0,
    String documentType = 'INVOICE', // 'INVOICE' | 'PROPOSAL'
    String? notes,
  }) async {
    final doc = pw.Document(
      title: '$documentType $invoiceNumber - $clientName',
      author: freelancerName,
      creator: 'ConnectHub',
    );

    final subtotal = calculateSubtotal(items);
    final taxAmount = subtotal * (taxPercent / 100);
    final total = subtotal + taxAmount;
    final dateStr = DateFormat('MMM d, yyyy').format(DateTime.now());

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      freelancerName,
                      style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                    ),
                    if (freelancerEmail.trim().isNotEmpty)
                      pw.Text(freelancerEmail, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      documentType,
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
                    ),
                    pw.Text('#$invoiceNumber', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 12),
            pw.Text('BILL TO:', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
            pw.SizedBox(height: 3),
            pw.Text(clientName, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 10),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              headers: ['Description', 'Qty', 'Unit Price', 'Amount'],
              data: items
                  .map((i) => [
                        i.description,
                        '${i.quantity}',
                        '\$${i.unitPriceUsd.toStringAsFixed(2)}',
                        '\$${i.lineTotal.toStringAsFixed(2)}',
                      ])
                  .toList(),
            ),
            pw.SizedBox(height: 18),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Subtotal: \$${subtotal.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 11)),
                  if (taxPercent > 0)
                    pw.Text('Tax (${taxPercent.toStringAsFixed(1)}%): \$${taxAmount.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 11)),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'TOTAL: \$${total.toStringAsFixed(2)}',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ),
            if (notes != null && notes.trim().isNotEmpty) ...[
              pw.SizedBox(height: 24),
              pw.Text('Notes & Payment Terms:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(notes.trim(), style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700)),
            ],
            pw.Spacer(),
            pw.Text('Generated with ConnectHub Freelance Suite', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey500)),
          ],
        ),
      ),
    );

    return doc.save();
  }

  static Future<void> shareInvoicePdf({
    required String freelancerName,
    required String freelancerEmail,
    required String clientName,
    required String invoiceNumber,
    required List<InvoiceLineItem> items,
    double taxPercent = 0,
    String documentType = 'INVOICE',
    String? notes,
  }) async {
    final bytes = await buildInvoicePdfBytes(
      freelancerName: freelancerName,
      freelancerEmail: freelancerEmail,
      clientName: clientName,
      invoiceNumber: invoiceNumber,
      items: items,
      taxPercent: taxPercent,
      documentType: documentType,
      notes: notes,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${documentType.toLowerCase()}_$invoiceNumber.pdf',
    );
  }
}
