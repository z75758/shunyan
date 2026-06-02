import 'dart:io';
import 'package:flutter/material.dart';
import '../models/status_post.dart';
import '../services/db_service.dart';
import '../services/storage_service.dart';

class StatusProvider extends ChangeNotifier {
  final DbService _db;
  final StorageService _storage;
  List<StatusPost> _posts = [];
  bool _isLoading = false;
  final Map<String, String> _userNames = {};

  StatusProvider(this._db, this._storage);

  List<StatusPost> get posts => _posts;
  bool get isLoading => _isLoading;
  Map<String, String> get userNames => _userNames;

  void loadPosts(List<String> contactIds) {
    _db.statusPostsStream(contactIds).listen((posts) {
      _posts = posts;
      for (final post in posts) {
        if (!_userNames.containsKey(post.authorId)) {
          _fetchUserName(post.authorId);
        }
      }
      notifyListeners();
    });
  }

  Future<void> _fetchUserName(String uid) async {
    final user = await _db.getUser(uid);
    if (user != null) {
      _userNames[uid] = user.username;
      notifyListeners();
    }
  }

  String getUserName(String uid) => _userNames[uid] ?? uid;

  Future<void> createPost({required String authorId, required String text, required List<File> imageFiles}) async {
    _isLoading = true; notifyListeners();
    final urls = <String>[];
    for (final f in imageFiles) { urls.add(await _storage.uploadStatusImage(authorId, f)); }
    await _db.createStatusPost(StatusPost(postId: '', authorId: authorId, text: text, imageUrls: urls, createdAt: DateTime.now()));
    _isLoading = false; notifyListeners();
  }

  Future<void> toggleLike(String postId, String userId) async {
    final post = _posts.firstWhere((p) => p.postId == postId);
    await _db.toggleLike(postId, userId, !post.likedBy.contains(userId));
  }

  Future<void> addComment(String postId, StatusComment comment) async => _db.addComment(postId, comment);
  Stream<List<StatusComment>> commentsStream(String postId) => _db.commentsStream(postId);
}
