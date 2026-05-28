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

  StatusProvider(this._db, this._storage);

  List<StatusPost> get posts => _posts;
  bool get isLoading => _isLoading;

  void loadPosts(List<String> contactIds) {
    _db.statusPostsStream(contactIds).listen((posts) {
      _posts = posts;
      notifyListeners();
    });
  }

  Future<void> createPost({
    required String authorId,
    required String text,
    required List<File> imageFiles,
  }) async {
    _isLoading = true;
    notifyListeners();

    final imageUrls = <String>[];
    for (final file in imageFiles) {
      final url = await _storage.uploadStatusImage(authorId, file);
      imageUrls.add(url);
    }

    final post = StatusPost(
      postId: '',
      authorId: authorId,
      text: text,
      imageUrls: imageUrls,
      createdAt: DateTime.now(),
    );

    await _db.createStatusPost(post);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleLike(String postId, String userId) async {
    final post = _posts.firstWhere((p) => p.postId == postId);
    final isLiked = post.likedBy.contains(userId);
    await _db.toggleLike(postId, userId, !isLiked);
  }

  Future<void> addComment(String postId, StatusComment comment) async {
    await _db.addComment(postId, comment);
  }

  Stream<List<StatusComment>> commentsStream(String postId) {
    return _db.commentsStream(postId);
  }
}
