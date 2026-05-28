import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../models/user.dart';
import '../services/db_service.dart';

class ContactsProvider extends ChangeNotifier {
  final DbService _db;

  List<Contact> _contacts = [];
  List<FriendRequest> _incomingRequests = [];
  bool _isLoading = false;

  ContactsProvider(this._db);

  List<Contact> get contacts => _contacts;
  List<Contact> get acceptedContacts =>
      _contacts.where((c) => c.status == ContactStatus.accepted).toList();
  List<FriendRequest> get incomingRequests => _incomingRequests;
  bool get isLoading => _isLoading;

  void loadContacts(String userId) {
    _db.userContactsStream(userId).listen((contacts) {
      _contacts = contacts;
      notifyListeners();
    });
  }

  void loadIncomingRequests(String userId) {
    _db.incomingFriendRequestsStream(userId).listen((requests) {
      _incomingRequests = requests;
      notifyListeners();
    });
  }

  Future<AppUser?> findUserByPhone(String phoneNumber) async {
    return _db.findUserByPhone(phoneNumber);
  }

  Future<List<AppUser>> searchUsers(String query) async {
    return _db.searchUsers(query);
  }

  Future<void> sendFriendRequest({
    required String fromUid,
    required String toUid,
    String? message,
  }) async {
    final request = FriendRequest(
      requestId: '',
      fromUid: fromUid,
      toUid: toUid,
      status: 'pending',
      createdAt: DateTime.now(),
      message: message,
    );
    await _db.sendFriendRequest(request);
  }

  Future<void> acceptFriendRequest(String requestId, FriendRequest request,
      String currentUserId) async {
    await _db.updateFriendRequest(requestId, {'status': 'accepted'});

    final now = DateTime.now();
    final contact1 = Contact(
      contactId: request.fromUid,
      addedAt: now,
      status: ContactStatus.accepted,
    );
    final contact2 = Contact(
      contactId: request.toUid,
      addedAt: now,
      status: ContactStatus.accepted,
    );

    await _db.addContact(request.toUid, contact1);
    await _db.addContact(request.fromUid, contact2);
  }

  Future<void> rejectFriendRequest(String requestId) async {
    await _db.updateFriendRequest(requestId, {'status': 'rejected'});
  }

  Future<void> removeContact(String userId, String contactId) async {
    await _db.updateContact(userId, contactId, {'status': 'blocked'});
  }
}
