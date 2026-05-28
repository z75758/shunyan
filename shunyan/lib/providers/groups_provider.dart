import 'package:flutter/material.dart';
import '../models/chat_group.dart';
import '../services/db_service.dart';

class GroupsProvider extends ChangeNotifier {
  final DbService _db;

  List<ChatGroup> _groups = [];
  bool _isLoading = false;

  GroupsProvider(this._db);

  List<ChatGroup> get groups => _groups;
  bool get isLoading => _isLoading;

  void loadGroups(String userId) {
    _db.userGroupsStream(userId).listen((groups) {
      _groups = groups;
      notifyListeners();
    });
  }

  Future<String> createGroup({
    required String name,
    required int colorIndex,
    required String createdBy,
    required List<String> memberIds,
  }) async {
    _isLoading = true;
    notifyListeners();

    final group = ChatGroup(
      groupId: '',
      name: name,
      colorIndex: colorIndex,
      memberIds: [createdBy, ...memberIds],
      createdBy: createdBy,
      createdAt: DateTime.now(),
    );

    final groupId = await _db.createGroup(group);
    _isLoading = false;
    notifyListeners();
    return groupId;
  }

  Future<void> updateGroup(String groupId, Map<String, dynamic> data) async {
    await _db.updateGroup(groupId, data);
  }

  Future<void> deleteGroup(String groupId) async {
    await _db.deleteGroup(groupId);
  }

  Future<void> addMembersToGroup(
      String groupId, List<String> memberIds) async {
    await _db.addGroupMembers(groupId, memberIds);
  }

  ChatGroup? getGroupById(String groupId) {
    try {
      return _groups.firstWhere((g) => g.groupId == groupId);
    } catch (_) {
      return null;
    }
  }
}
