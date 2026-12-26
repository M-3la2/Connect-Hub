import 'package:cloud_firestore/cloud_firestore.dart';

/// Digital product listed on a builder's storefront (inspired by Gumroad).
class DigitalProductModel {
  final String id;
  final String title;
  final String description;
  final String category; // 'UI Kit' | 'Boilerplate' | 'E-Book' | 'Template'
  final double priceUsd;
  final String checkoutUrl;

  const DigitalProductModel({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'Template',
    this.priceUsd = 0,
    required this.checkoutUrl,
  });

  String get formattedPrice =>
      priceUsd <= 0 ? 'Free' : '\$${priceUsd.toStringAsFixed(priceUsd.truncateToDouble() == priceUsd ? 0 : 2)}';

  factory DigitalProductModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return DigitalProductModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Template',
      priceUsd: (map['priceUsd'] as num?)?.toDouble() ?? 0,
      checkoutUrl: (map['checkoutUrl'] as String?) ?? '',
    );
  }

  factory DigitalProductModel.fromDoc(DocumentSnapshot doc) =>
      DigitalProductModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'title': title.trim(),
        'description': description.trim(),
        'category': category,
        'priceUsd': priceUsd,
        'checkoutUrl': checkoutUrl.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };
}
