import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../../services/analytics_service.dart';
import '../models/marketplace_model.dart';

class MarketplaceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'marketplace';

  Stream<List<MarketplaceItem>> getItemsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MarketplaceItem.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addItem(MarketplaceItem item, List<File> imageFiles) async {
    List<String> uploadedUrls = [];
    
    for (var imageFile in imageFiles) {
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        quality: 70,
      );
      if (compressedBytes != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${uploadedUrls.length}.jpg';
        final ref = _storage.ref().child('marketplace/images/$fileName');
        await ref.putData(compressedBytes, SettableMetadata(contentType: 'image/jpeg'));
        final url = await ref.getDownloadURL();
        uploadedUrls.add(url);
      }
    }

    final newItem = MarketplaceItem(
      id: '',
      title: item.title,
      description: item.description,
      category: item.category,
      type: item.type,
      condition: item.condition,
      price: item.price,
      imageUrls: uploadedUrls,
      createdAt: DateTime.now(),
      ownerId: item.ownerId,
    );

    await _firestore.collection(_collection).add(newItem.toMap());
    await AnalyticsService.recordNewPost(item.title, 'Marketplace');
  }
}
