enum ContactStatus { pending, accepted, blocked }

class Contact {
  final String contactId;
  final String? alias;
  final DateTime addedAt;
  final ContactStatus status;

  Contact({
    required this.contactId,
    this.alias,
    required this.addedAt,
    this.status = ContactStatus.accepted,
  });

  factory Contact.fromMap(Map<String, dynamic> map, String contactId) {
    return Contact(
      contactId: contactId,
      alias: map['alias'] as String?,
      addedAt: DateTime.parse(map['added_at'] as String),
      status: ContactStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String),
        orElse: () => ContactStatus.accepted,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'alias': alias,
      'added_at': addedAt.toIso8601String(),
      'status': status.name,
    };
  }
}

class FriendRequest {
  final String requestId;
  final String fromUid;
  final String toUid;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;
  final String? message;

  FriendRequest({
    required this.requestId,
    required this.fromUid,
    required this.toUid,
    required this.status,
    required this.createdAt,
    this.message,
  });

  factory FriendRequest.fromMap(Map<String, dynamic> map, String requestId) {
    return FriendRequest(
      requestId: requestId,
      fromUid: map['from_uid'] as String,
      toUid: map['to_uid'] as String,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      message: map['message'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from_uid': fromUid,
      'to_uid': toUid,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'message': message,
    };
  }
}
