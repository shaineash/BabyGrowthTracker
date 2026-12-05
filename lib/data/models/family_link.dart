import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared family info written by the Mother at `families/{motherEmail}`.
/// A Father who links with her email + full name reads it to get the
/// pregnancy / baby details automatically.
class FamilyLink {
  FamilyLink({
    required this.motherEmail,
    required this.motherName,
    required this.isPregnant,
    this.pregnancyWeek,
    this.dueDate,
    this.babyName = '',
    this.babyBirthDate,
  });

  final String motherEmail;
  final String motherName;
  final bool isPregnant;
  final int? pregnancyWeek;
  final DateTime? dueDate;
  final String babyName;
  final DateTime? babyBirthDate;

  factory FamilyLink.fromMap(String email, Map<String, dynamic> m) {
    DateTime? date(dynamic v) => v is Timestamp ? v.toDate() : null;
    return FamilyLink(
      motherEmail: email,
      motherName: (m['motherName'] as String?) ?? '',
      isPregnant: (m['isPregnant'] as bool?) ?? true,
      pregnancyWeek: (m['pregnancyWeek'] as num?)?.toInt(),
      dueDate: date(m['dueDate']),
      babyName: (m['babyName'] as String?) ?? '',
      babyBirthDate: date(m['babyBirthDate']),
    );
  }
}

/// A friendly error shown when linking fails.
class LinkException implements Exception {
  LinkException(this.message);
  final String message;

  @override
  String toString() => message;
}