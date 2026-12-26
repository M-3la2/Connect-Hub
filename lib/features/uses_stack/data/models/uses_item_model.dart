import 'package:cloud_firestore/cloud_firestore.dart';

/// Uses.tech-style tool/gear entry for a developer's `/uses` & AI Stack page.
class UsesItemModel {
  final String id;
  final String category; // Hardware | Editor & Terminal | AI & Agentic Stack | Design & Productivity
  final String name;
  final String why;
  final String? url;

  const UsesItemModel({
    required this.id,
    required this.category,
    required this.name,
    required this.why,
    this.url,
  });

  factory UsesItemModel.fromMap(Map<String, dynamic> map, String id) {
    return UsesItemModel(
      id: id,
      category: (map['category'] ?? 'AI & Agentic Stack').toString(),
      name: (map['name'] ?? '').toString(),
      why: (map['why'] ?? '').toString(),
      url: map['url']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'category': category,
        'name': name,
        'why': why,
        if (url != null && url!.isNotEmpty) 'url': url,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
