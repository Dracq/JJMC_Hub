import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event_model.dart';
import '../services/events_service.dart';

final eventsServiceProvider = Provider<EventsService>((ref) {
  return EventsService();
});

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  
  void updateDate(DateTime date) {
    state = DateTime(date.year, date.month, date.day);
  }
}

class EventTypeFilterNotifier extends Notifier<String> {
  @override
  String build() => 'Cultural';

  void setEventType(String type) {
    state = type;
  }
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);
final eventTypeFilterProvider = NotifierProvider<EventTypeFilterNotifier, String>(EventTypeFilterNotifier.new);

final eventsStreamProvider = StreamProvider<List<EventModel>>((ref) {
  return ref.watch(eventsServiceProvider).getEventsStream();
});

final filteredEventsByTypeProvider = StreamProvider<List<EventModel>>((ref) {
  final eventType = ref.watch(eventTypeFilterProvider);
  return ref.watch(eventsServiceProvider).getEventsByTypeStream(eventType);
});

final eventsForSelectedDateProvider = Provider<AsyncValue<List<EventModel>>>((ref) {
  final eventsAsync = ref.watch(filteredEventsByTypeProvider);
  final selectedDate = ref.watch(selectedDateProvider);

  return eventsAsync.whenData((events) {
    return events.where((event) {
      return event.date.year == selectedDate.year &&
             event.date.month == selectedDate.month &&
             event.date.day == selectedDate.day;
    }).toList();
  });
});

final eventsMapProvider = Provider<AsyncValue<Map<DateTime, List<EventModel>>>>((ref) {
  final eventsAsync = ref.watch(filteredEventsByTypeProvider);
  return eventsAsync.whenData((events) {
    final Map<DateTime, List<EventModel>> eventMap = {};
    for (var event in events) {
      final normalizedDate = DateTime(event.date.year, event.date.month, event.date.day);
      if (eventMap[normalizedDate] == null) {
        eventMap[normalizedDate] = [];
      }
      eventMap[normalizedDate]!.add(event);
    }
    return eventMap;
  });
});
