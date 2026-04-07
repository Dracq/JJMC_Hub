import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/analytics_service.dart';
import '../models/event_model.dart';

class EventsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'events';

  Stream<List<EventModel>> getEventsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => EventModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Stream<List<EventModel>> getEventsByTypeStream(String eventType) {
    return _firestore
        .collection(_collection)
        .where('eventType', isEqualTo: eventType)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => EventModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addEvent(EventModel event) async {
    await _firestore.collection(_collection).add(event.toMap());
    await AnalyticsService.recordNewPost(event.title, 'Events');
  }
}
