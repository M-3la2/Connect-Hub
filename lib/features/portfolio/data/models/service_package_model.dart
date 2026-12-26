import 'package:cloud_firestore/cloud_firestore.dart';

/// Fixed-scope 1:1 Mentorship or Freelance Service Package
/// (inspired by Topmate.io & Contra Services) stored under `users/{uid}/services`.
class ServicePackageModel {
  final String id;
  final String title;
  final String description;
  final String category; // 'Mentorship' | 'Code Review' | 'Freelance' | 'Consulting'
  final int durationMinutes;
  final double priceUsd; // 0 = Free
  final String? bookingUrl;
  final bool isVisible;

  const ServicePackageModel({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'Mentorship',
    this.durationMinutes = 30,
    this.priceUsd = 0,
    this.bookingUrl,
    this.isVisible = true,
  });

  String get formattedPrice =>
      priceUsd <= 0 ? 'Free' : '\$${priceUsd.toStringAsFixed(priceUsd.truncateToDouble() == priceUsd ? 0 : 2)}';

  factory ServicePackageModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return ServicePackageModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Mentorship',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
      priceUsd: (map['priceUsd'] as num?)?.toDouble() ?? 0,
      bookingUrl: map['bookingUrl'] as String?,
      isVisible: (map['isVisible'] as bool?) ?? true,
    );
  }

  factory ServicePackageModel.fromDoc(DocumentSnapshot doc) =>
      ServicePackageModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'title': title.trim(),
        'description': description.trim(),
        'category': category,
        'durationMinutes': durationMinutes,
        'priceUsd': priceUsd,
        if (bookingUrl != null && bookingUrl!.trim().isNotEmpty)
          'bookingUrl': bookingUrl!.trim(),
        'isVisible': isVisible,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
