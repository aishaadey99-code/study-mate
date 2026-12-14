import 'package:cloud_firestore/cloud_firestore.dart';

class Subject {
  const Subject({
    required this.id,
    required this.uid,
    required this.name,
    required this.colorValue,
    this.code = '',
    this.description = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String name;
  final String code;
  final String description;
  final int colorValue;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Subject.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Subject ${document.id} has no data.');
    }

    return Subject(
      id: document.id,
      uid: _requiredString(data, 'uid'),
      name: _requiredString(data, 'name'),
      code: _optionalString(data, 'code'),
      description: _optionalString(data, 'description'),
      colorValue: _requiredInt(data, 'colorValue'),
      createdAt: _optionalDate(data, 'createdAt'),
      updatedAt: _optionalDate(data, 'updatedAt'),
    );
  }

  Map<String, Object?> toFirestore() => {
    'uid': uid,
    'name': name,
    'code': code,
    'description': description,
    'colorValue': colorValue,
  };
}

String _requiredString(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value is! String || value.isEmpty) {
    throw FormatException('Subject field "$field" is missing or invalid.');
  }
  return value;
}

String _optionalString(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null) {
    return '';
  }
  if (value is! String) {
    throw FormatException('Subject field "$field" is invalid.');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value is! int) {
    throw FormatException('Subject field "$field" is missing or invalid.');
  }
  return value;
}

DateTime? _optionalDate(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null) {
    return null;
  }
  if (value is! Timestamp) {
    throw FormatException('Subject field "$field" is invalid.');
  }
  return value.toDate();
}
