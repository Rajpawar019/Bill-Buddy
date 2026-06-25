import 'package:cloud_firestore/cloud_firestore.dart';

class Group {
  final String groupId;
  final String groupName;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String createdBy;
  final DateTime createdAt;

  Group({
    required this.groupId,
    required this.groupName,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'groupName': groupName,
      'destination': destination,
      'startDate': startDate,
      'endDate': endDate,
      'createdBy': createdBy,
      'createdAt': createdAt,
    };
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      groupId: map['groupId'] ?? '',
      groupName: map['groupName'] ?? '',
      destination: map['destination'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
