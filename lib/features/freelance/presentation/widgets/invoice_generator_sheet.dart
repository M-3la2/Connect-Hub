import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/freelance/services/invoice_pdf_service.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Opens the Freelance Invoice & Proposal PDF Generator modal sheet.
Future<void> showInvoiceGeneratorSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _InvoiceGeneratorBody(user: user, onShowSnack: onShowSnack),
  );
}

class _InvoiceGeneratorBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _InvoiceGeneratorBody({required this.user, required this.onShowSnack});

  @override
  State<_InvoiceGeneratorBody> createState() => _InvoiceGeneratorBodyState();
}

class _InvoiceGeneratorBodyState extends State<_InvoiceGeneratorBody> {
  final _clientCtrl = TextEditingController();
  final _itemCtrl = TextEditingController(text: 'Flutter App Milestone Delivery');
  final _priceCtrl = TextEditingController(text: '1200');
  final _taxCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController(text: 'Payment due within 14 days via bank transfer or Stripe.');
  String _docType = 'INVOICE';
  bool _generating = false;

  @override
  void dispose() {
    _clientCtrl.dispose();
    _itemCtrl.dispose();
    _priceCtrl.dispose();
    _taxCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportPdf() async {
    if (_clientCtrl.text.trim().isEmpty || _itemCtrl.text.trim().isEmpty) {
      widget.onShowSnack('Enter client name and service description.', isError: true);
      return;
    }
    setState(() => _generating = true);
    try {
      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      final tax = double.tryParse(_taxCtrl.text.trim()) ?? 0;
      final invNum = 'CH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      await FreelanceInvoicePdfService.shareInvoicePdf(
        freelancerName: widget.user.name,
        freelancerEmail: widget.user.email,
        clientName: _clientCtrl.text.trim(),
        invoiceNumber: invNum,
        items: [InvoiceLineItem(description: _itemCtrl.text.trim(), unitPriceUsd: price)],
        taxPercent: tax,
        documentType: _docType,
        notes: _notesCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _generating = false);
        widget.onShowSnack('Failed to generate PDF: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: AppColors.glassBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Freelance Invoice & Proposal PDF', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: ['INVOICE', 'PROPOSAL']
                  .map((t) => ChoiceChip(
                        label: Text(t),
                        selected: t == _docType,
                        onSelected: (_) => setState(() => _docType = t),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            TextField(controller: _clientCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Client / Company Name')),
            const SizedBox(height: 8),
            TextField(controller: _itemCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Milestone / Service Description')),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Amount (USD)'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _taxCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Tax %'))),
              ],
            ),
            const SizedBox(height: 8),
            TextField(controller: _notesCtrl, maxLines: 2, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Payment Terms & Notes')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _generating ? null : _exportPdf,
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                label: Text(_generating ? 'Generating PDF...' : 'Generate & Share $_docType PDF', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );
}
