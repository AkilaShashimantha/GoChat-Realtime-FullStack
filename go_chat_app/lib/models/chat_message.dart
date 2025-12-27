class ChatMessage {
  final String id;
  final String sender;
  final String content;
  final String type;
  final DateTime timestamp; // අලුතින් එකතු කළා

  ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    this.type = 'chat',
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      sender: json['sender'],
      content: json['content'],
      type: json['type'],
      timestamp: DateTime.parse(json['timestamp']), // String එක DateTime එකක් කරනවා
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'content': content,
      'type': type,
      'timestamp': timestamp.toIso8601String(), // DateTime එක String එකක් කරනවා
    };
  }
}