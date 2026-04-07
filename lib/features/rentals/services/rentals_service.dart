import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../../services/analytics_service.dart';
import '../models/rental_model.dart';

class RentalsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'rentals';

  Stream<List<RentalItem>> getItemsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RentalItem.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addItem(RentalItem item, List<File> imageFiles) async {
    List<String> uploadedUrls = [];
    
    for (var imageFile in imageFiles) {
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        quality: 70,
      );
      if (compressedBytes != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${uploadedUrls.length}.jpg';
        final ref = _storage.ref().child('rentals/images/$fileName');
        await ref.putData(compressedBytes, SettableMetadata(contentType: 'image/jpeg'));
        final url = await ref.getDownloadURL();
        uploadedUrls.add(url);
      }
    }

    final newItem = RentalItem(
      id: '',
      title: item.title,
      rent: item.rent,
      location: item.location,
      amenities: item.amenities,
      roommatePreference: item.roommatePreference,
      imageUrls: uploadedUrls,
      createdAt: DateTime.now(),
      ownerId: item.ownerId,
    );

    await _firestore.collection(_collection).add(newItem.toMap());
    await AnalyticsService.recordNewPost(item.title, 'Rentals');
  }
}
