import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/challenges/data/models/daily_challenge_model.dart';
import 'package:connecthub/features/freelance/services/invoice_pdf_service.dart';

void main() {
  group('FreelanceInvoicePdfService', () {
    test('calculates subtotal, tax, and generates valid PDF bytes', () async {
      const items = [
        InvoiceLineItem(description: 'Flutter Web Portfolio', quantity: 1, unitPriceUsd: 1000),
        InvoiceLineItem(description: 'FastAPI AI Integration', quantity: 2, unitPriceUsd: 250),
      ];

      expect(FreelanceInvoicePdfService.calculateSubtotal(items), 1500);
      expect(FreelanceInvoicePdfService.calculateTotal(items: items, taxPercent: 10), 1650);

      final bytes = await FreelanceInvoicePdfService.buildInvoicePdfBytes(
        freelancerName: 'Mohamed Alaa',
        freelancerEmail: 'mohamed@example.com',
        clientName: 'Acme Corp',
        invoiceNumber: 'CH-1001',
        items: items,
        taxPercent: 10,
      );

      expect(bytes, isNotEmpty);
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('DailyChallengeItem', () {
    test('selects deterministic challenge and dateKey for any date', () {
      final d1 = DateTime.utc(2026, 12, 21);
      final d2 = DateTime.utc(2026, 12, 22);

      final c1 = DailyChallengeItem.forDate(d1);
      final c2 = DailyChallengeItem.forDate(d2);

      expect(DailyChallengeItem.dateKey(d1), '2026-12-21');
      expect(c1.id, isNot(equals(c2.id)));
      expect(c1.options, isNotEmpty);
      expect(c1.explanation, isNotEmpty);
    });
  });
}
