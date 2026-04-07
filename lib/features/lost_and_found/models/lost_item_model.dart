import 'package:cloud_firestore/cloud_firestore.dart';

class LostItem {
  final String id;
  final String title;
  final String description;
  final String type; // 'Lost' or 'Found'
  final String date;
  final String location;
  final String? imageUrl;
  final DateTime? createdAt;
  final String ownerId;

  LostItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.date,
    required this.location,
    this.imageUrl,
    this.createdAt,
    required this.ownerId,
  });

  factory LostItem.fromMap(Map<String, dynamic> data, String documentId) {
    return LostItem(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'Lost',
      date: data['date'] ?? '',
      location: data['location'] ?? '',
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'date': date,
      'location': location,
      'imageUrl': imageUrl,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'ownerId': ownerId,
    };
  }
}
