import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';
import '../models/chat_group.dart';
import '../models/contact.dart';
import '../models/status_post.dart';
import '../models/message.dart';
import '../models/conversation.dart';

class DbService {
  final SupabaseClient _client = Supabase.instance.client;

  // ── Users ──

  Future<void> createUser(AppUser user) async {
    await _client.from('users').insert(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    try {
      final data =
          await _client.from('users').select().eq('uid', uid).single();
      return AppUser.fromMap(data);
    } catch (_) {
      return null;
    }
  }

  Stream<AppUser?> userStream(String uid) {
    final s = _client.from('users').stream(primaryKey: ['uid']);
    s.eq('uid', uid);
    return s.map((rows) {
      final match = rows.firstOrNull;
      return match != null ? AppUser.fromMap(match) : null;
    });
  }

  Future<AppUser?> findUserByPhone(String phoneNumber) async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('phone_number', phoneNumber)
          .limit(1)
          .maybeSingle();
      if (data == null) return null;
      return AppUser.fromMap(data);
    } catch (_) {
      return null;
    }
  }

  Future<List<AppUser>> searchUsers(String query) async {
    final data = await _client
        .from('users')
        .select()
        .gte('username', query)
        .lte('username', '$query￿')
        .limit(20);
    return (data as List).map((d) => AppUser.fromMap(d)).toList();
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _client.from('users').update(data).eq('uid', uid);
  }

  // ── Groups ──

  Stream<List<ChatGroup>> userGroupsStream(String userId) {
    // Stream entire groups table and filter in Dart (array contains not supported on stream builder)
    return _client
        .from('groups')
        .stream(primaryKey: ['id'])
        .map((rows) => rows
            .where((r) => (r['member_ids'] as List).contains(userId))
            .map((d) => ChatGroup.fromMap(d, d['id'] as String))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Future<String> createGroup(ChatGroup group) async {
    final data = await _client
        .from('groups')
        .insert(group.toMap())
        .select('id')
        .single();
    final groupId = data['id'] as String;

    for (final memberId in group.memberIds) {
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': memberId,
        'role': memberId == group.createdBy ? 'admin' : 'member',
      });
    }

    return groupId;
  }

  Future<void> updateGroup(String groupId, Map<String, dynamic> data) async {
    await _client.from('groups').update(data).eq('id', groupId);
  }

  Future<void> deleteGroup(String groupId) async {
    await _client.from('group_members').delete().eq('group_id', groupId);
    await _client.from('groups').delete().eq('id', groupId);
  }

  Future<void> addGroupMembers(String groupId, List<String> memberIds) async {
    final group = await _client
        .from('groups')
        .select('member_ids')
        .eq('id', groupId)
        .single();
    final currentIds = List<String>.from(group['member_ids'] as List);
    final newIds = [...currentIds, ...memberIds];

    await _client
        .from('groups')
        .update({'member_ids': newIds}).eq('id', groupId);

    for (final memberId in memberIds) {
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': memberId,
        'role': 'member',
      });
    }
  }

  // ── Contacts ──

  Stream<List<Contact>> userContactsStream(String userId) {
    final s =
        _client.from('contacts').stream(primaryKey: ['user_id', 'contact_id']);
    s.eq('user_id', userId);
    return s.map((rows) => rows
        .map((d) => Contact.fromMap(d, d['contact_id'] as String))
        .toList());
  }

  Future<void> addContact(String userId, Contact contact) async {
    await _client.from('contacts').insert({
      'user_id': userId,
      'contact_id': contact.contactId,
      ...contact.toMap(),
    });
  }

  Future<void> updateContact(
      String userId, String contactId, Map<String, dynamic> data) async {
    await _client
        .from('contacts')
        .update(data)
        .eq('user_id', userId)
        .eq('contact_id', contactId);
  }

  // ── Friend Requests ──

  Stream<List<FriendRequest>> incomingFriendRequestsStream(String userId) {
    final s = _client.from('friend_requests').stream(primaryKey: ['id']);
    s.eq('to_uid', userId); // Only one eq filter supported; filter status in Dart
    return s.map((rows) => rows
        .where((r) =>
            r['to_uid'] == userId && r['status'] == 'pending')
        .map((d) => FriendRequest.fromMap(d, d['id'] as String))
        .toList());
  }

  Future<String> sendFriendRequest(FriendRequest request) async {
    final data = await _client
        .from('friend_requests')
        .insert(request.toMap())
        .select('id')
        .single();
    return data['id'] as String;
  }

  Future<void> updateFriendRequest(
      String requestId, Map<String, dynamic> data) async {
    await _client.from('friend_requests').update(data).eq('id', requestId);
  }

  // ── Status Posts ──

  Stream<List<StatusPost>> statusPostsStream(List<String> contactIds) {
    if (contactIds.isEmpty) {
      return Stream.value([]);
    }
    // Stream all status posts and filter in Dart (in_ not supported on stream builder)
    return _client
        .from('status_posts')
        .stream(primaryKey: ['id'])
        .map((rows) => rows
            .where((r) => contactIds.contains(r['author_id'] as String))
            .map((d) => StatusPost.fromMap(d, d['id'] as String))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Future<String> createStatusPost(StatusPost post) async {
    final data = await _client
        .from('status_posts')
        .insert(post.toMap())
        .select('id')
        .single();
    return data['id'] as String;
  }

  Future<void> toggleLike(String postId, String userId, bool isLiked) async {
    final post = await _client
        .from('status_posts')
        .select('liked_by')
        .eq('id', postId)
        .single();
    final likedBy = List<String>.from(post['liked_by'] as List);

    if (isLiked) {
      if (!likedBy.contains(userId)) likedBy.add(userId);
    } else {
      likedBy.remove(userId);
    }

    await _client
        .from('status_posts')
        .update({'liked_by': likedBy})
        .eq('id', postId);
  }

  Future<void> addComment(String postId, StatusComment comment) async {
    await _client.from('status_comments').insert({
      'post_id': postId,
      ...comment.toMap(),
    });

    final post = await _client
        .from('status_posts')
        .select('comment_count')
        .eq('id', postId)
        .single();
    final newCount = (post['comment_count'] as int) + 1;
    await _client
        .from('status_posts')
        .update({'comment_count': newCount})
        .eq('id', postId);
  }

  Stream<List<StatusComment>> commentsStream(String postId) {
    final s = _client.from('status_comments').stream(primaryKey: ['id']);
    s.eq('post_id', postId);
    s.order('created_at');
    return s.map((rows) => rows
        .map((d) => StatusComment.fromMap(d, d['id'] as String))
        .toList());
  }

  // ── Messages ──

  Stream<List<Message>> messagesStream(String conversationId) {
    final s = _client.from('messages').stream(primaryKey: ['id']);
    s.eq('conversation_id', conversationId);
    s.order('timestamp');
    s.limit(50);
    return s.map((rows) => rows
        .map((d) => Message.fromMap(d, d['id'] as String))
        .toList());
  }

  Future<void> sendMessage(Message message) async {
    await _client.from('messages').insert(message.toMap());
  }

  Future<void> updateMessageStatus(
      String conversationId, String messageId, String status) async {
    await _client
        .from('messages')
        .update({'status': status})
        .eq('id', messageId);
  }

  // ── Conversations ──

  Stream<List<Conversation>> conversationsStream(String userId) {
    final s = _client
        .from('conversations')
        .stream(primaryKey: ['user_id', 'conversation_id']);
    s.eq('user_id', userId);
    return s.map((rows) => rows.map((d) => Conversation.fromMap(d)).toList());
  }

  Future<void> upsertConversation(
      String userId, Conversation conversation) async {
    await _client.from('conversations').upsert({
      'user_id': userId,
      ...conversation.toMap(),
    });
  }

  Future<void> clearUnreadCount(
      String userId, String conversationId) async {
    await _client
        .from('conversations')
        .update({'unread_count': 0})
        .eq('user_id', userId)
        .eq('conversation_id', conversationId);
  }

  static String directConversationId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
}
