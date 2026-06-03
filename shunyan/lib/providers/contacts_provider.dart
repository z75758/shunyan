import 'dart:async';
import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../models/user.dart';
import '../services/db_service.dart';

class ContactsProvider extends ChangeNotifier {
  final DbService _db;
  List<Contact> _contacts = [];
  List<FriendRequest> _incomingRequests = [];
  bool _isLoading = false;
  StreamSubscription? _contactsSub;
  StreamSubscription? _requestsSub;
  final Map<String, String> _userNames = {};

  ContactsProvider(this._db);

  List<Contact> get contacts => _contacts;
  List<Contact> get acceptedContacts => _contacts.where((c) => c.status == ContactStatus.accepted).toList();
  List<FriendRequest> get incomingRequests => _incomingRequests;
  int get pendingRequestCount => _incomingRequests.where((r) => r.status == 'pending').length;
  bool get isLoading => _isLoading;

  String getUserName(String uid) => _userNames[uid] ?? uid.substring(0, 8);

  /// Start persistent real-time subscriptions for this user.
  void startListening(String userId) {
    _contactsSub?.cancel();
    _requestsSub?.cancel();

    _contactsSub = _db.userContactsStream(userId).listen((contacts) {
      _contacts = contacts;
      _fetchContactNames(contacts);
      notifyListeners();
    });

    _requestsSub = _db.incomingFriendRequestsStream(userId).listen((reqs) async {
      _incomingRequests = reqs;
      for (final req in reqs) {
        if (!_userNames.containsKey(req.fromUid)) {
          final user = await _db.getUser(req.fromUid);
          if (user != null) {
            _userNames[req.fromUid] = user.username;
          }
        }
      }
      notifyListeners();
    });
  }

  Future<void> _fetchContactNames(List<Contact> contacts) async {
    for (final contact in contacts) {
      if (!_userNames.containsKey(contact.contactId)) {
        final user = await _db.getUser(contact.contactId);
        if (user != null) {
          _userNames[contact.contactId] = user.username;
        }
      }
    }
    notifyListeners();
  }

  Future<AppUser?> findUserByAccount(String account) => _db.findUserByAccount(account);
  Future<List<AppUser>> searchUsers(String query) => _db.searchUsers(query);

  Future<void> sendFriendRequest({required String fromUid, required String toUid, String? message}) async {
    await _db.sendFriendRequest(FriendRequest(requestId: '', fromUid: fromUid, toUid: toUid, status: 'pending', createdAt: DateTime.now(), message: message));
  }

  Future<void> acceptFriendRequest(String requestId, FriendRequest request, String currentUserId) async {
    await _db.updateFriendRequest(requestId, {'status': 'accepted'});
    final now = DateTime.now();
    await _db.addContact(request.toUid, Contact(contactId: request.fromUid, addedAt: now));
    await _db.addContact(request.fromUid, Contact(contactId: request.toUid, addedAt: now));
  }

  Future<void> rejectFriendRequest(String requestId) async => _db.updateFriendRequest(requestId, {'status': 'rejected'});
  Future<void> removeContact(String userId, String contactId) async => _db.updateContact(userId, contactId, {'status': 'blocked'});

  void clearRequests() { _incomingRequests = []; notifyListeners(); }

  @override
  void dispose() {
    _contactsSub?.cancel();
    _requestsSub?.cancel();
    super.dispose();
  }
}
