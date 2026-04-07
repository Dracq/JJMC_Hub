import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../services/analytics_service.dart';
import '../models/academics_models.dart';

class AcademicsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _notesRef => _firestore.collection('academic_notes');
  CollectionReference<Map<String, dynamic>> get _ratingsRef => _firestore.collection('academic_note_ratings');
  CollectionReference<Map<String, dynamic>> get _timetableRef => _firestore.collection('academic_timetable');
  CollectionReference<Map<String, dynamic>> get _attendanceRef => _firestore.collection('academic_attendance');
  CollectionReference<Map<String, dynamic>> get _questionsRef => _firestore.collection('academic_exam_questions');
  CollectionReference<Map<String, dynamic>> get _topicsRef => _firestore.collection('academic_important_topics');
  CollectionReference<Map<String, dynamic>> get _flashcardsRef => _firestore.collection('academic_flashcards');
  CollectionReference<Map<String, dynamic>> get _syllabusRef => _firestore.collection('academic_syllabus');
  CollectionReference<Map<String, dynamic>> get _announcementsRef => _firestore.collection('academic_announcements');

  Stream<List<NoteDocument>> notesStream({String? subject, String? year}) {
    Query<Map<String, dynamic>> query = _notesRef.orderBy('createdAt', descending: true);
    if (subject != null && subject.isNotEmpty && subject != 'All') {
      query = query.where('subject', isEqualTo: subject);
    }
    if (year != null && year.isNotEmpty && year != 'All') {
      query = query.where('year', isEqualTo: year);
    }
    return query.snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => NoteDocument.fromMap(doc.data(), doc.id)).toList(),
        );
  }

  Future<void> uploadNote({
    required String title,
    required String subject,
    required String year,
    required String uploadedBy,
    required String uploadedByName,
    required File pdfFile,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${pdfFile.path.split('\\').last}';
    final ref = _storage.ref().child('academics/notes/$uploadedBy/$fileName');
    await ref.putFile(pdfFile);
    final url = await ref.getDownloadURL();

    final note = NoteDocument(
      id: '',
      title: title,
      subject: subject,
      year: year,
      uploadedBy: uploadedBy,
      uploadedByName: uploadedByName,
      pdfUrl: url,
      ratingCount: 0,
      ratingTotal: 0,
      createdAt: DateTime.now(),
    );

    await _notesRef.add(note.toMap());
    await AnalyticsService.recordNewPost(title, 'Academics Notes');
  }

  Future<void> rateNote({required String noteId, required String userId, required double rating}) async {
    final ratingDocId = '${noteId}_$userId';
    final ratingRef = _ratingsRef.doc(ratingDocId);
    final noteRef = _notesRef.doc(noteId);

    await _firestore.runTransaction((transaction) async {
      final noteSnapshot = await transaction.get(noteRef);
      if (!noteSnapshot.exists) return;

      final currentData = noteSnapshot.data()!;
      final currentTotal = (currentData['ratingTotal'] ?? 0).toDouble();
      final currentCount = currentData['ratingCount'] ?? 0;

      final existingRatingSnapshot = await transaction.get(ratingRef);
      if (existingRatingSnapshot.exists) {
        final oldValue = (existingRatingSnapshot.data()!['rating'] ?? 0).toDouble();
        final updatedTotal = currentTotal - oldValue + rating;
        transaction.update(noteRef, {'ratingTotal': updatedTotal});
        transaction.update(ratingRef, {'rating': rating, 'updatedAt': FieldValue.serverTimestamp()});
      } else {
        transaction.update(noteRef, {
          'ratingTotal': currentTotal + rating,
          'ratingCount': currentCount + 1,
        });
        transaction.set(ratingRef, {
          'noteId': noteId,
          'userId': userId,
          'rating': rating,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Stream<List<TimetableEntry>> timetableStream(String ownerId) {
    return _timetableRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('weekday')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => TimetableEntry.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> upsertTimetableEntry(TimetableEntry entry) async {
    if (entry.id.isEmpty) {
      await _timetableRef.add(entry.toMap());
      return;
    }
    await _timetableRef.doc(entry.id).set(entry.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteTimetableEntry(String id) async {
    await _timetableRef.doc(id).delete();
  }

  Stream<List<AttendanceRecord>> attendanceStream(String ownerId) {
    return _attendanceRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('subject')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => AttendanceRecord.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> upsertAttendance(AttendanceRecord record) async {
    if (record.id.isEmpty) {
      await _attendanceRef.add(record.toMap());
      return;
    }
    await _attendanceRef.doc(record.id).set(record.toMap(), SetOptions(merge: true));
  }

  Stream<List<ExamQuestion>> examQuestionsStream(String ownerId) {
    return _questionsRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ExamQuestion.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addExamQuestion(ExamQuestion question, {File? attachment}) async {
    String? fileUrl = question.fileUrl;
    if (attachment != null) {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${attachment.path.split('\\').last}';
      final ref = _storage.ref().child('academics/exam_questions/${question.ownerId}/$fileName');
      await ref.putFile(attachment);
      fileUrl = await ref.getDownloadURL();
    }

    await _questionsRef.add(
      ExamQuestion(
        id: '',
        subject: question.subject,
        year: question.year,
        title: question.title,
        description: question.description,
        fileUrl: fileUrl,
        ownerId: question.ownerId,
      ).toMap(),
    );
  }

  Stream<List<ImportantTopic>> importantTopicsStream(String ownerId) {
    return _topicsRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ImportantTopic.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addImportantTopic(ImportantTopic topic) async {
    await _topicsRef.add(topic.toMap());
  }

  Stream<List<FlashcardItem>> flashcardsStream(String ownerId) {
    return _flashcardsRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => FlashcardItem.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addFlashcard(FlashcardItem card) async {
    await _flashcardsRef.add(card.toMap());
  }

  Stream<List<SyllabusTopic>> syllabusStream(String ownerId) {
    return _syllabusRef
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('subject')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => SyllabusTopic.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addSyllabusTopic(SyllabusTopic topic) async {
    await _syllabusRef.add(topic.toMap());
  }

  Future<void> markSyllabusComplete({required String id, required bool isCompleted}) async {
    await _syllabusRef.doc(id).update({'isCompleted': isCompleted, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Stream<List<Announcement>> announcementsStream() {
    return _announcementsRef
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Announcement.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> postAnnouncement({required String title, required String body, required String postedBy}) async {
    await _announcementsRef.add(
      Announcement(id: '', title: title, body: body, postedBy: postedBy, createdAt: DateTime.now()).toMap(),
    );
    await AnalyticsService.recordNewPost(title, 'Academics Announcements');
  }

  Future<bool> isUserAdmin(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final data = userDoc.data();
    if (data == null) return false;
    final role = (data['role'] ?? '').toString().toLowerCase();
    final email = (data['email'] ?? '').toString().toLowerCase();
    return role == 'admin' || email == 'admin@college.edu';
  }
}
