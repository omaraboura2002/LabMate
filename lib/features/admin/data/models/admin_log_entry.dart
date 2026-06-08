import 'package:cloud_firestore/cloud_firestore.dart';

class AdminLogEntry {
  const AdminLogEntry({
    required this.id,
    required this.action,
    required this.actorName,
    required this.details,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String actorName;
  final String details;
  final DateTime? createdAt;

  factory AdminLogEntry.fromMap(String id, Map<String, dynamic> map) {
    final rawTimestamp = map['createdAt'];
    DateTime? createdAt;
    if (rawTimestamp is Timestamp) {
      createdAt = rawTimestamp.toDate();
    }

    return AdminLogEntry(
      id: id,
      action: (map['action'] as String?) ?? 'unknown_action',
      actorName: (map['actorName'] as String?) ?? 'Admin',
      details: (map['details'] as String?) ?? '',
      createdAt: createdAt,
    );
  }
}
