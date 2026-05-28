enum MessageType { text, image, system }

enum MessageStatus { sent, delivered, read }

class Message {
  final String messageId;
  final String conversationId;
  final String senderId;
  final String? text;
  final String? imageUrl;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;

  Message({
    required this.messageId,
    required this.conversationId,
    required this.senderId,
    this.text,
    this.imageUrl,
    required this.type,
    required this.timestamp,
    this.status = MessageStatus.sent,
  });

  factory Message.fromMap(Map<String, dynamic> map, String messageId) {
    return Message(
      messageId: messageId,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      text: map['text'] as String?,
      imageUrl: map['image_url'] as String?,
      type: MessageType.values.firstWhere(
        (e) => e.name == (map['type'] as String),
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'sent'),
        orElse: () => MessageStatus.sent,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversation_id': conversationId,
      'sender_id': senderId,
      'text': text,
      'image_url': imageUrl,
      'type': type.name,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'status': status.name,
    };
  }
}
