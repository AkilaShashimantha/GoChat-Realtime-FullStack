import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  final String username;
  const ChatScreen({super.key, required this.username});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController =
      ScrollController(); // Auto scroll සඳහා

  // WebSocket Connection
  final _channel = WebSocketChannel.connect(
    Uri.parse('ws://192.168.8.114:8080/ws'),
  );

  // මැසේජ් ලිස්ට් එක
  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    // සර්වර් එකෙන් එන දත්ත වලට ඇහුම්කන් දීම
    _channel.stream.listen((data) {
      setState(() {
        var jsonData = jsonDecode(data);
        var incomingMsg = ChatMessage.fromJson(jsonData);

        if (incomingMsg.type == 'delete') {
          _messages.removeWhere((m) => m.id == incomingMsg.id);
        } else {
          // එකම මැසේජ් එක දෙපාරක් වැටීම වැළැක්වීමට
          if (!_messages.any((m) => m.id == incomingMsg.id)) {
            _messages.add(incomingMsg);
          }
        }
      });
      _scrollToBottom();
    });
  }

  // අලුත් මැසේජ් එකක් ආවම පල්ලෙහාට scroll කරන function එක
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD), // WhatsApp background color
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("WhatsApp Style Chat", style: TextStyle(fontSize: 18)),
            Text(
              "Logged in as: ${widget.username}",
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF075E54),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];

                // වැදගත්ම කොටස: තමන්ද එවුවේ කියලා බලන logic එක
                bool isMe = msg.sender.trim() == widget.username.trim();

                return GestureDetector(
                onLongPress: () => _showDeleteOptions(msg, isMe),
                  child: Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 10,
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? const Color(0xFFDCF8C6) : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: isMe
                              ? const Radius.circular(12)
                              : const Radius.circular(0),
                          bottomRight: isMe
                              ? const Radius.circular(0)
                              : const Radius.circular(12),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 1,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isMe)
                            Text(
                              msg.sender,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF075E54),
                              ),
                            ),
                          Text(
                            msg.content,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                              ),
                              if (isMe) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.done_all,
                                  size: 14,
                                  color: Colors.blue,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          CircleAvatar(
            backgroundColor: const Color(0xFF075E54),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_controller.text.trim().isNotEmpty) {
      final msg = ChatMessage(
        id: const Uuid().v4(),
        sender: widget.username,
        content: _controller.text.trim(),
        timestamp: DateTime.now(),
        type: 'chat',
      );
      _channel.sink.add(jsonEncode(msg.toJson()));
      _controller.clear();
      _scrollToBottom();
    }
  }

  // void _showDeleteDialog(String messageId) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text("Delete Message?"),
  //       content: const Text("This will delete the message for everyone."),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Cancel"),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             _deleteMessage(messageId);
  //             Navigator.pop(context);
  //           },
  //           child: const Text("Delete", style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // void _deleteMessage(String messageId) {
  //   final deleteRequest = ChatMessage(
  //     id: messageId,
  //     sender: widget.username,
  //     content: "",
  //     timestamp: DateTime.now(),
  //     type: 'delete',
  //   );
  //   _channel.sink.add(jsonEncode(deleteRequest.toJson()));
  // }

  void _showDeleteOptions(ChatMessage msg, bool isMe) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Delete for Me (හැමෝටම පේනවා)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text("Delete for me"),
              onTap: () {
                setState(() {
                  _messages.removeWhere((m) => m.id == msg.id);
                });
                Navigator.pop(context);
              },
            ),
            // Delete for Everyone (තමන්ගේ මැසේජ් එකක් නම් විතරයි පේන්නේ)
            if (isMe)
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text("Delete for everyone"),
                onTap: () {
                  _deleteMessageForEveryone(msg.id);
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.grey),
              title: const Text("Cancel"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    },
  );
}

void _deleteMessageForEveryone(String messageId) {
  final deleteRequest = ChatMessage(
    id: messageId,
    sender: widget.username,
    content: "",
    timestamp: DateTime.now(),
    type: 'delete',
  );
  // සර්වර් එකට යවනවා - එතකොට හැමෝගෙම ඇප් වලින් මැකෙනවා
  _channel.sink.add(jsonEncode(deleteRequest.toJson()));
}

  @override
  void dispose() {
    _channel.sink.close();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
