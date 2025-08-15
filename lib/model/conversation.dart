import 'message.dart';

class Conversation {
  final String id; // ID cuộc trò chuyện (ví dụ: kết hợp user1 + user2)
  final String userId; // ID người còn lại trong cuộc trò chuyện
  final String username; // Tên người đó (hiển thị lên UI)
  final String? avatarUrl; // Ảnh đại diện người đó
  final Message lastMessage; // Tin nhắn gần nhất

  Conversation({
    required this.id,
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.lastMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'username': username,
      'avatarUrl': avatarUrl,
      'lastMessage': lastMessage.toMap(),
    };
  }

  factory Conversation.fromMap(Map<String, dynamic> map) {
    return Conversation(
      id: map['id'],
      userId: map['userId'],
      username: map['username'],
      avatarUrl: map['avatarUrl'],
      lastMessage: Message.fromMap(map['lastMessage']),
    );
  }
}