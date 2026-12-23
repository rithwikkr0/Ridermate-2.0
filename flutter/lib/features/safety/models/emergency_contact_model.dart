String? personalNumber(String raw) {
  var n = raw.replaceAll(RegExp(r'[\s().-]'), '');
  if (n.startsWith('00')) n = '+${n.substring(2)}';
  if (RegExp(r'^0?[6-9]\d{9}$').hasMatch(n)) {
    n = '+91${n.substring(n.length - 10)}';
  }
  if (RegExp(r'^91[6-9]\d{9}$').hasMatch(n)) n = '+$n';
  if (n.startsWith('+91') && !RegExp(r'^\+91[6-9]\d{9}$').hasMatch(n)) {
    return null;
  }
  if (n.startsWith('+1') && !RegExp(r'^\+1[2-9]\d{9}$').hasMatch(n)) {
    return null;
  }
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(n) ? n : null;
}

/// RiderMate 2.0 — Canonical Emergency Contact Model
class EmergencyContact {
  final String id;
  final String userId;
  final String name;
  final String phoneNumber;
  final String relationship;
  final bool isPrimary;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EmergencyContact({
    required this.id,
    required this.userId,
    required this.name,
    required this.phoneNumber,
    this.relationship = 'Contact',
    this.isPrimary = false,
    required this.createdAt,
    required this.updatedAt,
  });

  EmergencyContact copyWith({
    String? id,
    String? userId,
    String? name,
    String? phoneNumber,
    String? relationship,
    bool? isPrimary,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone_number': phoneNumber,
      'relationship': relationship,
      'is_primary': isPrimary ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.tryParse(val.toString()) ?? DateTime.now();
    }

    return EmergencyContact(
      id: map['id'] as String? ?? '',
      userId: map['user_id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phoneNumber:
          map['phone_number'] as String? ?? map['phone'] as String? ?? '',
      relationship:
          map['relationship'] as String? ??
          map['relation'] as String? ??
          'Contact',
      isPrimary:
          (map['is_primary'] == 1 ||
          map['is_primary'] == true ||
          map['order_index'] == 0),
      createdAt: parseDate(map['created_at']),
      updatedAt: parseDate(map['updated_at']),
    );
  }
}
