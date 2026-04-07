import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsService {
  static Future<void> recordNewPost(String title, String module) async {
    final firestore = FirebaseFirestore.instance;
    
    // Globally increment cumulative post counters
    await firestore.collection('analytics').doc('globalStats').set({
      'totalPosts': FieldValue.increment(1)
    }, SetOptions(merge: true));

    // Dispatch short-lived marker tripping background notification streams universally
    await firestore.collection('recent_posts').add({
      'title': title,
      'module': module,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> recordNewUser() async {
    final firestore = FirebaseFirestore.instance;
    await firestore.collection('analytics').doc('globalStats').set({
      'totalUsers': FieldValue.increment(1)
    }, SetOptions(merge: true));
  }
}
