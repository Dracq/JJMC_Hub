import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore;

  DatabaseService(this._firestore);

  String _normalizeStudentId(String studentId) => studentId.trim().toLowerCase();

  Future<bool> isStudentIdTaken({required String studentId, String? exceptUid}) async {
    final trimmed = studentId.trim();
    if (trimmed.isEmpty) return false;

    final normalized = _normalizeStudentId(trimmed);

    final query = await _firestore
        .collection('users')
        .where('studentIdNormalized', isEqualTo: normalized)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      final legacy = await _firestore
          .collection('users')
          .where('studentId', isEqualTo: trimmed)
          .limit(1)
          .get();
      if (legacy.docs.isEmpty) return false;
      return legacy.docs.first.id != exceptUid;
    }

    return query.docs.first.id != exceptUid;
  }

  Future<void> ensureUniqueStudentId({required String studentId, required String uid}) async {
    final trimmed = studentId.trim();
    if (trimmed.isEmpty) {
      throw Exception('Student ID is required.');
    }

    final exists = await isStudentIdTaken(studentId: trimmed, exceptUid: uid);
    if (exists) {
      throw Exception('This Student ID is already registered');
    }
  }

  Future<void> saveUser(UserModel user) async {
    try {
      await ensureUniqueStudentId(studentId: user.studentId, uid: user.uid);

      final docRef = _firestore.collection('users').doc(user.uid);
      final existing = await docRef.get();

      final data = {
        ...user.toMap(),
        'studentIdNormalized': _normalizeStudentId(user.studentId),
      };

      if (!existing.exists) {
        data['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch user data: $e');
    }
  }

  Future<void> toggleSavedPost(String uid, String postId, bool isSaved) async {
    final ref = _firestore.collection('users').doc(uid);
    if (isSaved) {
      await ref.update({'savedPostIds': FieldValue.arrayUnion([postId])});
    } else {
      await ref.update({'savedPostIds': FieldValue.arrayRemove([postId])});
    }
  }

  Future<void> updateProfile(UserModel upU) async {
    await ensureUniqueStudentId(studentId: upU.studentId, uid: upU.uid);
    await _firestore.collection('users').doc(upU.uid).update({
      'name': upU.name,
      'course': upU.course,
      'year': upU.year,
      'phoneNumber': upU.phoneNumber,
      'studentId': upU.studentId,
      'studentIdNormalized': _normalizeStudentId(upU.studentId),
    });
  }
}
