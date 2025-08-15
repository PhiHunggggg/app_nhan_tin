class Message{
  final int? id;
  final String senderid;
  final String receiverid;
  final String content;
  final DateTime timestamp;
  final String? status;
  final String? type;

  Message({
    this.id,
    required this.senderid,
    required this.receiverid,
    required this.content,
    required this.timestamp,
    this.status,
    this.type,
});

  Map<String, dynamic> toJson() => {
    'senderId': senderid,
    'receiverId': receiverid,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
    'status': status,
    'type': type,
  };

  Map<String, dynamic> toMap() => toJson();

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      senderid: json['senderId'],
      receiverid: json['receiverId'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      status: json['status'],
      type: json['type'],
    );
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      senderid: map['senderId'],
      receiverid: map['receiverId'],
      content: map['content'],
      timestamp: DateTime.parse(map['timestamp']),
      status: map['status'],
    );
  }

}