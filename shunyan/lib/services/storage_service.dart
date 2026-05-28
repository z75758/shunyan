import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String> uploadAvatar(String userId, File file) async {
    final path = 'avatars/$userId.jpg';
    await _client.storage.from('avatars').upload(path, file, fileOptions: const FileOptions(upsert: true));
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<String> uploadStatusImage(String userId, File file) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${userId}_$timestamp.jpg';
    await _client.storage.from('status_images').upload(path, file);
    return _client.storage.from('status_images').getPublicUrl(path);
  }

  Future<String> uploadChatImage(String conversationId, File file) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${conversationId}_$timestamp.jpg';
    await _client.storage.from('chat_images').upload(path, file);
    return _client.storage.from('chat_images').getPublicUrl(path);
  }
}
