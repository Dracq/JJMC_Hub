import 'package:cloud_firestore/cloud_firestore.dart';

class MarketplaceItem {
  final String id;
  final String title;
  final String description;
  final String category; // Vehicles, Electronics, Others
  final String type; // Sell, Rent
  final String condition;
  final double price;
  final List<String> imageUrls;
  final DateTime? createdAt;
  final String ownerId;

  MarketplaceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.condition,
    required this.price,
    required this.imageUrls,
    this.createdAt,
    required this.ownerId,
  });

  factory MarketplaceItem.fromMap(Map<String, dynamic> data, String documentId) {
    return MarketplaceItem(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'Others',
      type: data['type'] ?? 'Sell',
      condition: data['condition'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'type': type,
      'condition': condition,
      'price': price,
      'imageUrls': imageUrls,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'ownerId': ownerId,
    };
  }
}
