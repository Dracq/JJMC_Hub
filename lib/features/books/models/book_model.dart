import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String subject;
  final String description;
  final String condition;
  final String type; // Sell, Rent, Free
  final double price;
  final String? pdfUrl;
  final bool isSold;
  final DateTime? createdAt;
  final String ownerId;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.subject,
    required this.description,
    required this.condition,
    required this.type,
    required this.price,
    this.pdfUrl,
    this.isSold = false,
    this.createdAt,
    required this.ownerId,
  });

  factory Book.fromMap(Map<String, dynamic> data, String documentId) {
    return Book(
      id: documentId,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      subject: data['subject'] ?? '',
      description: data['description'] ?? '',
      condition: data['condition'] ?? '',
      type: data['type'] ?? 'Sell',
      price: (data['price'] ?? 0.0).toDouble(),
      pdfUrl: data['pdfUrl'],
      isSold: data['isSold'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'subject': subject,
      'description': description,
      'condition': condition,
      'type': type,
      'price': price,
      'pdfUrl': pdfUrl,
      'isSold': isSold,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'ownerId': ownerId,
    };
  }
}
