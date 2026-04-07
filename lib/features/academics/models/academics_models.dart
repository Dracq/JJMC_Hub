import 'package:cloud_firestore/cloud_firestore.dart';

class NoteDocument {
  final String id;
  final String title;
  final String subject;
  final String year;
  final String uploadedBy;
  final String uploadedByName;
  final String pdfUrl;
  final int ratingCount;
  final double ratingTotal;
  final DateTime? createdAt;

  const NoteDocument({
    required this.id,
    required this.title,
    required this.subject,
    required this.year,
    required this.uploadedBy,
    required this.uploadedByName,
    required this.pdfUrl,
    required this.ratingCount,
    required this.ratingTotal,
    this.createdAt,
  });

  double get averageRating => ratingCount == 0 ? 0 : ratingTotal / ratingCount;

  factory NoteDocument.fromMap(Map<String, dynamic> data, String id) {
    return NoteDocument(
      id: id,
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      year: data['year'] ?? '',
      uploadedBy: data['uploadedBy'] ?? '',
      uploadedByName: data['uploadedByName'] ?? 'Unknown',
      pdfUrl: data['pdfUrl'] ?? '',
      ratingCount: data['ratingCount'] ?? 0,
      ratingTotal: (data['ratingTotal'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'year': year,
      'uploadedBy': uploadedBy,
      'uploadedByName': uploadedByName,
      'pdfUrl': pdfUrl,
      'ratingCount': ratingCount,
      'ratingTotal': ratingTotal,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}

class TimetableEntry {
  final String id;
  final String title;
  final String category;
  final String subject;
  final int weekday;
  final String startTime;
  final String endTime;
  final String location;
  final bool reminderEnabled;
  final int reminderMinutesBefore;
  final String ownerId;

  const TimetableEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.subject,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.reminderEnabled,
    required this.reminderMinutesBefore,
    required this.ownerId,
  });

  factory TimetableEntry.fromMap(Map<String, dynamic> data, String id) {
    return TimetableEntry(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? 'Daily',
      subject: data['subject'] ?? '',
      weekday: data['weekday'] ?? 1,
      startTime: data['startTime'] ?? '09:00',
      endTime: data['endTime'] ?? '10:00',
      location: data['location'] ?? '',
      reminderEnabled: data['reminderEnabled'] ?? false,
      reminderMinutesBefore: data['reminderMinutesBefore'] ?? 15,
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'subject': subject,
      'weekday': weekday,
      'startTime': startTime,
      'endTime': endTime,
      'location': location,
      'reminderEnabled': reminderEnabled,
      'reminderMinutesBefore': reminderMinutesBefore,
      'ownerId': ownerId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class AttendanceRecord {
  final String id;
  final String subject;
  final int attendedClasses;
  final int totalClasses;
  final double requiredPercentage;
  final String ownerId;

  const AttendanceRecord({
    required this.id,
    required this.subject,
    required this.attendedClasses,
    required this.totalClasses,
    required this.requiredPercentage,
    required this.ownerId,
  });

  double get currentPercentage {
    if (totalClasses == 0) return 0;
    return (attendedClasses / totalClasses) * 100;
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> data, String id) {
    return AttendanceRecord(
      id: id,
      subject: data['subject'] ?? '',
      attendedClasses: data['attendedClasses'] ?? 0,
      totalClasses: data['totalClasses'] ?? 0,
      requiredPercentage: (data['requiredPercentage'] ?? 75).toDouble(),
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'attendedClasses': attendedClasses,
      'totalClasses': totalClasses,
      'requiredPercentage': requiredPercentage,
      'ownerId': ownerId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class ExamQuestion {
  final String id;
  final String subject;
  final String year;
  final String title;
  final String description;
  final String? fileUrl;
  final String ownerId;

  const ExamQuestion({
    required this.id,
    required this.subject,
    required this.year,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.ownerId,
  });

  factory ExamQuestion.fromMap(Map<String, dynamic> data, String id) {
    return ExamQuestion(
      id: id,
      subject: data['subject'] ?? '',
      year: data['year'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      fileUrl: data['fileUrl'],
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'year': year,
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class ImportantTopic {
  final String id;
  final String subject;
  final String topic;
  final String note;
  final String ownerId;

  const ImportantTopic({
    required this.id,
    required this.subject,
    required this.topic,
    required this.note,
    required this.ownerId,
  });

  factory ImportantTopic.fromMap(Map<String, dynamic> data, String id) {
    return ImportantTopic(
      id: id,
      subject: data['subject'] ?? '',
      topic: data['topic'] ?? '',
      note: data['note'] ?? '',
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'topic': topic,
      'note': note,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class FlashcardItem {
  final String id;
  final String subject;
  final String question;
  final String answer;
  final String ownerId;

  const FlashcardItem({
    required this.id,
    required this.subject,
    required this.question,
    required this.answer,
    required this.ownerId,
  });

  factory FlashcardItem.fromMap(Map<String, dynamic> data, String id) {
    return FlashcardItem(
      id: id,
      subject: data['subject'] ?? '',
      question: data['question'] ?? '',
      answer: data['answer'] ?? '',
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'question': question,
      'answer': answer,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class SyllabusTopic {
  final String id;
  final String subject;
  final String topic;
  final bool isCompleted;
  final String ownerId;

  const SyllabusTopic({
    required this.id,
    required this.subject,
    required this.topic,
    required this.isCompleted,
    required this.ownerId,
  });

  factory SyllabusTopic.fromMap(Map<String, dynamic> data, String id) {
    return SyllabusTopic(
      id: id,
      subject: data['subject'] ?? '',
      topic: data['topic'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'topic': topic,
      'isCompleted': isCompleted,
      'ownerId': ownerId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class Announcement {
  final String id;
  final String title;
  final String body;
  final String postedBy;
  final DateTime? createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.postedBy,
    this.createdAt,
  });

  factory Announcement.fromMap(Map<String, dynamic> data, String id) {
    return Announcement(
      id: id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      postedBy: data['postedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'postedBy': postedBy,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
