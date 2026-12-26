import 'package:cloud_firestore/cloud_firestore.dart';

/// Cal.com-style customizable 1:1 meeting Event Type.
class BookingEventTypeModel {
  final String id;
  final String slug;
  final String title;
  final String description;
  final int durationMinutes;
  final double priceUsd;
  final String availabilityWindow;
  final bool active;

  const BookingEventTypeModel({
    required this.id,
    required this.slug,
    required this.title,
    this.description = '',
    this.durationMinutes = 30,
    this.priceUsd = 0,
    this.availabilityWindow = 'Mon–Thu · 16:00–20:00 UTC',
    this.active = true,
  });

  String get formattedPrice => priceUsd <= 0 ? 'Free' : '\$${priceUsd.toStringAsFixed(0)}';

  String bookingUrl(String baseUrl, String handle) {
    final cleanBase = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return '$cleanBase/u/$handle/book/$slug';
  }

  static String slugify(String title) {
    final lower = title.toLowerCase().trim();
    final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    return cleaned.isEmpty ? 'meeting' : cleaned;
  }

  factory BookingEventTypeModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingEventTypeModel(
      id: id,
      slug: (map['slug'] ?? 'meeting').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
      priceUsd: (map['priceUsd'] as num?)?.toDouble() ?? 0,
      availabilityWindow: (map['availabilityWindow'] ?? 'Mon–Thu · 16:00–20:00 UTC').toString(),
      active: map['active'] != false,
    );
  }

  Map<String, dynamic> toMap() => {
        'slug': slug,
        'title': title,
        'description': description,
        'durationMinutes': durationMinutes,
        'priceUsd': priceUsd,
        'availabilityWindow': availabilityWindow,
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
