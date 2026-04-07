import 'package:cloud_firestore/cloud_firestore.dart';

class RentalItem {
  final String id;
  final String title;
  final double rent;
  final String location;
  final String amenities;
  final String roommatePreference;
  final List<String> imageUrls;
  final DateTime? createdAt;
  final String ownerId;

  RentalItem({
    required this.id,
    required this.title,
    required this.rent,
    required this.location,
    required this.amenities,
    required this.roommatePreference,
    required this.imageUrls,
    this.createdAt,
    required this.ownerId,
  });

  factory RentalItem.fromMap(Map<String, dynamic> data, String documentId) {
    return RentalItem(
      id: documentId,
      title: data['title'] ?? '',
      rent: (data['rent'] ?? 0.0).toDouble(),
      location: data['location'] ?? '',
      amenities: data['amenities'] ?? '',
      roommatePreference: data['roommatePreference'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'rent': rent,
      'location': location,
      'amenities': amenities,
      'roommatePreference': roommatePreference,
      'imageUrls': imageUrls,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'ownerId': ownerId,
    };
  }
}
