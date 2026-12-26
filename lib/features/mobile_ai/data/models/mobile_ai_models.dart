import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 7: Business Card / Event Badge OCR Field Parser (always reviewed by human before saving).
class ParsedBusinessCard {
  final String name;
  final String email;
  final String company;

  const ParsedBusinessCard({
    required this.name,
    required this.email,
    required this.company,
  });

  static ParsedBusinessCard parseRawOcrText(String rawText) {
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final emailMatch = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}').firstMatch(rawText);
    final email = emailMatch?.group(0) ?? '';
    final nonEmailLines = lines.where((l) => !l.contains('@')).toList();
    final name = nonEmailLines.isNotEmpty ? nonEmailLines.first : '';
    final company = nonEmailLines.length >= 2 ? nonEmailLines[1] : '';
    return ParsedBusinessCard(name: name, email: email, company: company);
  }
}

/// Inline Multi-Language Chat Translation preserving original text (EN / AR / FR / ES).
class InlineTranslationResult {
  final String originalText;
  final String targetLanguage;
  final String translatedText;

  const InlineTranslationResult({
    required this.originalText,
    required this.targetLanguage,
    required this.translatedText,
  });

  static InlineTranslationResult translatePreview({
    required String text,
    required String targetLanguage, // en | ar | fr | es
  }) {
    final label = switch (targetLanguage) {
      'ar' => '[AR Translation]',
      'fr' => '[Traduction FR]',
      'es' => '[Traducción ES]',
      _ => '[EN Translation]',
    };
    return InlineTranslationResult(
      originalText: text,
      targetLanguage: targetLanguage,
      translatedText: '$label $text',
    );
  }
}

/// Smart Priority Push Notification Digest preferences with quiet hours.
class DigestNotificationPrefs {
  final String frequency; // daily | weekly | off
  final bool recruiterMessages;
  final bool bookingAlerts;
  final bool crmFollowUps;
  final String quietHoursRange;

  const DigestNotificationPrefs({
    this.frequency = 'daily',
    this.recruiterMessages = true,
    this.bookingAlerts = true,
    this.crmFollowUps = true,
    this.quietHoursRange = '22:00–08:00',
  });

  Map<String, dynamic> toMap() => {
        'frequency': frequency,
        'recruiterMessages': recruiterMessages,
        'bookingAlerts': bookingAlerts,
        'crmFollowUps': crmFollowUps,
        'quietHoursRange': quietHoursRange,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
