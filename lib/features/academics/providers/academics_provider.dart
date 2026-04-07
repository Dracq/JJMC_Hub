import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/auth_provider.dart';
import '../models/academics_models.dart';
import '../services/academics_service.dart';

final academicsServiceProvider = Provider<AcademicsService>((ref) {
  return AcademicsService();
});

class NotesSubjectFilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setFilter(String value) {
    state = value;
  }
}

class NotesYearFilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setFilter(String value) {
    state = value;
  }
}

class TimetableCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void setCategory(String value) {
    state = value;
  }
}

final notesSubjectFilterProvider = NotifierProvider<NotesSubjectFilterNotifier, String>(
  NotesSubjectFilterNotifier.new,
);
final notesYearFilterProvider = NotifierProvider<NotesYearFilterNotifier, String>(
  NotesYearFilterNotifier.new,
);
final timetableCategoryProvider = NotifierProvider<TimetableCategoryNotifier, String>(
  TimetableCategoryNotifier.new,
);

final notesStreamProvider = StreamProvider.autoDispose<List<NoteDocument>>((ref) {
  final subject = ref.watch(notesSubjectFilterProvider);
  final year = ref.watch(notesYearFilterProvider);
  return ref.watch(academicsServiceProvider).notesStream(subject: subject, year: year);
});

final timetableStreamProvider = StreamProvider.autoDispose<List<TimetableEntry>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <TimetableEntry>[]);
  }
  return ref.watch(academicsServiceProvider).timetableStream(user.uid);
});

final filteredTimetableProvider = Provider<AsyncValue<List<TimetableEntry>>>((ref) {
  final selected = ref.watch(timetableCategoryProvider);
  final entries = ref.watch(timetableStreamProvider);
  return entries.whenData((items) {
    if (selected == 'All') return items;
    return items.where((item) => item.category == selected).toList();
  });
});

final attendanceStreamProvider = StreamProvider.autoDispose<List<AttendanceRecord>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <AttendanceRecord>[]);
  }
  return ref.watch(academicsServiceProvider).attendanceStream(user.uid);
});

final examQuestionsStreamProvider = StreamProvider.autoDispose<List<ExamQuestion>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <ExamQuestion>[]);
  }
  return ref.watch(academicsServiceProvider).examQuestionsStream(user.uid);
});

final importantTopicsStreamProvider = StreamProvider.autoDispose<List<ImportantTopic>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <ImportantTopic>[]);
  }
  return ref.watch(academicsServiceProvider).importantTopicsStream(user.uid);
});

final flashcardsStreamProvider = StreamProvider.autoDispose<List<FlashcardItem>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <FlashcardItem>[]);
  }
  return ref.watch(academicsServiceProvider).flashcardsStream(user.uid);
});

final syllabusStreamProvider = StreamProvider.autoDispose<List<SyllabusTopic>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const <SyllabusTopic>[]);
  }
  return ref.watch(academicsServiceProvider).syllabusStream(user.uid);
});

final announcementsStreamProvider = StreamProvider.autoDispose<List<Announcement>>((ref) {
  return ref.watch(academicsServiceProvider).announcementsStream();
});

final isAcademicsAdminProvider = FutureProvider.autoDispose<bool>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return false;
  return ref.watch(academicsServiceProvider).isUserAdmin(user.uid);
});
