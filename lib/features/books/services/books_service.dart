import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../services/analytics_service.dart';
import '../models/book_model.dart';

class BooksService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'books';

  Stream<List<Book>> getBooksStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Book.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addBook(Book book, File? pdfFile) async {
    String? pdfUrl;
    
    if (pdfFile != null) {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.pdf';
      final ref = _storage.ref().child('books/pdfs/$fileName');
      await ref.putFile(pdfFile);
      pdfUrl = await ref.getDownloadURL();
    }

    final newBook = Book(
      id: '',
      title: book.title,
      author: book.author,
      subject: book.subject,
      description: book.description,
      condition: book.condition,
      type: book.type,
      price: book.price,
      pdfUrl: pdfUrl,
      isSold: book.isSold,
      createdAt: DateTime.now(),
      ownerId: book.ownerId,
    );

    await _firestore.collection(_collection).add(newBook.toMap());
    await AnalyticsService.recordNewPost(newBook.title, 'Books Library');
  }

  Future<void> markAsSold(String bookId) async {
    await _firestore.collection(_collection).doc(bookId).update({'isSold': true});
  }

  Future<void> deleteBook(String bookId) async {
    await _firestore.collection(_collection).doc(bookId).delete();
  }
}
