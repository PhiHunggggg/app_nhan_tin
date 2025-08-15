import 'package:flutter/material.dart';
import '../db/message_database.dart';
import '../model/message.dart';
import '../services/auth_service.dart';
import '../constants/constants.dart';
import '../services/socket_service.dart';
import '../widget/message_bubble.dart';
import '../model/user.dart';
import 'dart:io';

class ChatScreen extends StatefulWidget {
  final User? currentUser;
  final User receiver;

  const ChatScreen({super.key, required this.currentUser, required this.receiver});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final MessageDatabase _db = MessageDatabase.instance;
  final AuthService _authService = AuthService();
  final List<Message> _messages = [];
  bool _isEmojiVisible = false;
  late String _currentUserId;
  final FocusNode _focusNode = FocusNode();

  final List<String> emojis = ['😀', '😂', '😍', '😭', '😡', '👍', '🎉', '❤️'];

  @override
  void initState() {
    super.initState();
    _init();

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() => _isEmojiVisible = false);
      }
    });
  }

  Future<void> _init() async {
    _currentUserId = (await _authService.getCurrentUserId()) ?? AppConstants.mockCurrentUserId;

    await SocketService().connect(userId: _currentUserId);

    SocketService().onMessageReceived((data) async {
      final msg = Message.fromJson(data);
      await _db.insertMessage(msg);
      setState(() => _messages.insert(0, msg));
    });

    final oldMessages = await _db.getMessages(_currentUserId, widget.receiver.id!);
    setState(() => _messages.addAll(oldMessages.reversed));
  }

  void _toggleEmojiPicker() {
    FocusScope.of(context).unfocus();
    setState(() => _isEmojiVisible = !_isEmojiVisible);
  }

  void _insertEmoji(String emoji) {
    final text = _messageController.text;
    final selection = _messageController.selection;

    final newText = text.replaceRange(selection.start, selection.end, emoji);
    _messageController.text = newText;

    final emojiEnd = selection.start + emoji.length;
    _messageController.selection = TextSelection.collapsed(offset: emojiEnd);
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final newMsg = Message(
      senderid: widget.currentUser!.id!,
      receiverid: widget.receiver.id!,
      content: text,
      timestamp: DateTime.now(),
    );

    SocketService().sendMessage(newMsg.toMap());
    await _db.insertMessage(newMsg);

    setState(() {
      _messages.insert(0, newMsg);
      _messageController.clear();
    });
  }

  @override
  void dispose() {
    SocketService().disconnect();
    _messageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Widget _buildEmojiPicker() {
    // Tạo danh sách emoji + 1 ô backspace ở cuối

    return Container(
      height: 250,
      color: Colors.grey[300],
      child: GridView.builder(
        itemCount: emojis.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8),
        itemBuilder: (context, index) {
          final emoji = emojis[index];
          final isBackspace = emoji == '⌫';

          return GestureDetector(
            onTap: () {
                _insertEmoji(emoji); // Hàm chèn emoji
            },
            child: Center(
              child: isBackspace
                  ? const Icon(Icons.backspace, size: 24)
                  : Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: Colors.grey[200],
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              focusNode: _focusNode,
              decoration: const InputDecoration(
                hintText: 'Nhập tin nhắn...',
                border: InputBorder.none,
              ),
              keyboardType: TextInputType.visiblePassword,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.emoji_emotions_outlined, color: Colors.indigoAccent),
            onPressed: _toggleEmojiPicker,
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: widget.receiver.avatar != null
                  ? FileImage(File(widget.receiver.avatar!))
                  : const AssetImage('assets/images/avatar.jpg') as ImageProvider,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.receiver.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return MessageBubble(
                  message: msg,
                  isMe: msg.senderid == _currentUserId,
                );
              },
            ),
          ),
          _buildMessageInput(),
          if (_isEmojiVisible) _buildEmojiPicker(),
        ],
      ),
    );
  }
}
