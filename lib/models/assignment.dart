import 'package:cloud_firestore/cloud_firestore.dart';

enum AssignmentPriority {
  low('Low', 0),
  medium('Medium', 1),
  high('High', 2);

  const AssignmentPriority(this.label, this.sortOrder);

  final String label;
  final int sortOrder;
}

enum AssignmentStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  const AssignmentStatus(this.label);

  final String label;
}

class Assignment {
  const Assignment({
    required this.id,
    required this.uid,
    required this.title,
    required this.subjectId,
    required this.dueAt,
    required this.priority,
    required this.status,
    this.description = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String description;
  final String subjectId;
  final DateTime dueAt;
  final AssignmentPriority priority;
  final AssignmentStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Assignment.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Assignment ${document.id} has no data.');
    }

    return Assignment(
      id: document.id,
      uid: _requiredString(data, 'uid'),
      title: _requiredString(data, 'title'),
      description: _optionalString(data, 'description'),
      subjectId: _requiredString(data, 'subjectId'),
      dueAt: _requiredDate(data, 'dueAt'),
      priority: _enumValue(AssignmentPriority.values, data, 'priority'),
      status: _enumValue(AssignmentStatus.values, data, 'status'),
      createdAt: _optionalDate(data, 'createdAt'),
      updatedAt: _optionalDate(data, 'updatedAt'),
    );
  }

  Map<String, Object?> toFirestore() => {
    'uid': uid,
    'title': title,
    'description': description,
    'subjectId': subjectId,
    'dueAt': Timestamp.fromDate(dueAt),
    'priority': priority.name,
    'status': status.name,
  };
}

T _enumValue<T extends Enum>(
  List<T> values,
  Map<String, dynamic> data,
  String field,
) {
  final value = data[field];
  for (final enumValue in values) {
    if (enumValue.name == value) {
      return enumValue;
    }
  }
  throw FormatException('Assignment field "$field" is missing or invalid.');
}

String _requiredString(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value is! String || value.isEmpty) {
    throw FormatException('Assignment field "$field" is missing or invalid.');
  }
  return value;
}

String _optionalString(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null) {
    return '';
  }
  if (value is! String) {
    throw FormatException('Assignment field "$field" is invalid.');
  }
  return value;
}

DateTime _requiredDate(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value is! Timestamp) {
    throw FormatException('Assignment field "$field" is missing or invalid.');
  }
  return value.toDate();
}

DateTime? _optionalDate(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null) {
    return null;
  }
  if (value is! Timestamp) {
    throw FormatException('Assignment field "$field" is invalid.');
  }
  return value.toDate();
}
