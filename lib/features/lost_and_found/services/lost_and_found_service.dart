import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../../services/analytics_service.dart';
import '../models/lost_item_model.dart';

class LostAndFoundService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'lost_and_found';

  Stream<List<LostItem>> getItemsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => LostItem.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addItem(LostItem item, File? imageFile) async {
    String? imageUrl;
    
    if (imageFile != null) {
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        quality: 70,
      );
      if (compressedBytes != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final ref = _storage.ref().child('lost_and_found/images/$fileName');
        await ref.putData(compressedBytes, SettableMetadata(contentType: 'image/jpeg'));
        imageUrl = await ref.getDownloadURL();
      }
    }

    final newItem = LostItem(
      id: '',
      title: item.title,
      description: item.description,
      type: item.type,
      date: item.date,
      location: item.location,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
      ownerId: item.ownerId,
    );

    await _firestore.collection(_collection).add(newItem.toMap());
    await AnalyticsService.recordNewPost(item.title, 'Lost & Found');
  }
}
