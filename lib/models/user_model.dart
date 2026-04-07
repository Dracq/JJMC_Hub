import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final String course;
  final String year;
  final String phoneNumber;
  final DateTime? createdAt;
  final List<String> savedPostIds;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.studentId,
    required this.course,
    required this.year,
    this.phoneNumber = '',
    this.createdAt,
    this.savedPostIds = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      studentId: map['studentId'] ?? '',
      course: map['course'] ?? 'MBBS',
      year: map['year'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      savedPostIds: List<String>.from(map['savedPostIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'studentId': studentId,
      'course': course,
      'year': year,
      'phoneNumber': phoneNumber,
      'savedPostIds': savedPostIds,
    };
  }

  UserModel copyWith({
    String? name,
    String? studentId,
    String? course,
    String? year,
    String? phoneNumber,
    List<String>? savedPostIds,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      course: course ?? this.course,
      year: year ?? this.year,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt,
      savedPostIds: savedPostIds ?? this.savedPostIds,
    );
  }
}
