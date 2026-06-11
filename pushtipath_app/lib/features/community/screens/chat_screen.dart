import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/chat_service.dart' as chat_svc;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _Message {
  final String text;
  final bool isMe;
  final String time;
  final _MsgStatus status;

  const _Message({
    required this.text,
    required this.isMe,
    required this.time,
    this.status = _MsgStatus.delivered,
  });
}

enum _MsgStatus { sent, delivered, read }

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _receiverId;
  String? _myId;

  final List<_Message> _messages = [
    _Message(
      text: 'আসালামুয়ালাইকুম আপা, কেমন আছেন?',
      isMe: false,
      time: '10:15 AM',
      status: _MsgStatus.read,
    ),
    _Message(
      text: 'ওয়ালাইকুম আসালাম, আলহামদুলিল্লাহ ভালো আছি।',
      isMe: true,
      time: '10:17 AM',
      status: _MsgStatus.read,
    ),
    _Message(
      text: 'বাচ্চার ওজন কি মেপেছিলেন?',
      isMe: false,
      time: '10:25 AM',
      status: _MsgStatus.read,
    ),
    _Message(
      text: 'জি, একটু কমেছে মনে হচ্ছে।',
      isMe: true,
      time: '10:28 AM',
      status: _MsgStatus.read,
    ),
    _Message(
      text: 'চিন্তার কারণ নেই। পুষ্টির পরিপূরকগুলো কি নিয়মিত খাওয়াচ্ছেন?',
      isMe: false,
      time: '10:30 AM',
      status: _MsgStatus.delivered,
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final receiverId = args?['receiverId'] as String?;
    if (receiverId != null && _receiverId == null) {
      _receiverId = receiverId;
      _myId = context.read<FirebaseAuthService>().currentUser?.id;
      if (_myId != null) {
        final svc = context.read<chat_svc.ChatService>();
        svc.loadMessages(myId: _myId!, otherId: receiverId);
        svc.subscribeToConversation(myId: _myId!, otherId: receiverId);
      }
    }
  }

  static const _kQuickReplies = [
    'জি, ধন্যবাদ',
    'বুঝতে পারিনি',
    'আরও বলুন',
    'ঠিক আছে',
  ];

  void _sendMessage([String? text]) {
    final msg = (text ?? _msgController.text).trim();
    if (msg.isEmpty) return;
    _msgController.clear();

    if (_receiverId != null && _myId != null) {
      context.read<chat_svc.ChatService>().sendMessage(
            senderId: _myId!,
            receiverId: _receiverId!,
            content: msg,
          );
    } else {
      setState(() {
        _messages.add(_Message(
          text: msg,
          isMe: true,
          time: _nowTime(),
          status: _MsgStatus.sent,
        ));
      });
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _nowTime() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _showCallDialog(BuildContext context, bool isVideo) {
    showDialog(
      context: context,
      builder: (ctx) {
        final args = ModalRoute.of(context)?.settings.arguments
            as Map<String, dynamic>?;
        final name = args?['name'] ?? 'Contact';
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFF00A651),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isVideo ? Icons.videocam : Icons.call,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isVideo ? 'ভিডিও কল' : 'অডিও কল',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'কল শুরু হচ্ছে...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text('বাতিল', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A651),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '${isVideo ? "ভিডিও" : "অডিও"} কল সংযুক্ত হচ্ছে...'),
                    backgroundColor: const Color(0xFF00A651),
                  ),
                );
              },
              icon: const Icon(Icons.call, color: Colors.white, size: 16),
              label: const Text('কল করুন',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    if (_receiverId != null) {
      context.read<chat_svc.ChatService>().unsubscribe();
    }
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>?;
    final name = args?['name'] as String? ?? 'Contact';
    final role = args?['role'] as String? ?? '';
    final avatar = args?['avatar'] as IconData? ?? Icons.person;
    final isOnline = args?['isOnline'] as bool? ?? false;
    final color =
        args?['color'] as Color? ?? const Color(0xFF00A651);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A651),
        iconTheme: const IconThemeData(color: Colors.white),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(avatar, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      if (isOnline) ...[
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4ADE80),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'অনলাইন',
                          style:
                              TextStyle(color: Color(0xFF4ADE80), fontSize: 11),
                        ),
                      ] else
                        Text(
                          role,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: Colors.white),
            onPressed: () => _showCallDialog(context, false),
            tooltip: 'অডিও কল',
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.white),
            onPressed: () => _showCallDialog(context, true),
            tooltip: 'ভিডিও কল',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () => _showOptions(context, name),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat date divider
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(child: Divider(color: Colors.grey.shade300)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'আজ',
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey.shade300)),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: _receiverId != null
                ? Consumer<chat_svc.ChatService>(
                    builder: (ctx, svc, _) {
                      final realMsgs = svc.messagesFor(_receiverId!);
                      if (svc.isLoading && realMsgs.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: realMsgs.length,
                        itemBuilder: (ctx, i) {
                          final m = realMsgs[i];
                          final fake = _Message(
                            text: m.content,
                            isMe: m.senderId == _myId,
                            time: '${m.createdAt.hour.toString().padLeft(2, '0')}:${m.createdAt.minute.toString().padLeft(2, '0')}',
                            status: m.isRead
                                ? _MsgStatus.read
                                : _MsgStatus.delivered,
                          );
                          return _MessageBubble(
                              msg: fake, contactColor: color);
                        },
                      );
                    },
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return _MessageBubble(msg: msg, contactColor: color);
                    },
                  ),
          ),

          // Quick replies
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: _kQuickReplies.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: 8),
              itemBuilder: (context, i) {
                return GestureDetector(
                  onTap: () => _sendMessage(_kQuickReplies[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A651).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF00A651).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _kQuickReplies[i],
                      style: const TextStyle(
                        color: Color(0xFF00A651),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Input bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.attach_file,
                        color: Colors.grey.shade500),
                    onPressed: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(
                      content: Text('ফাইল সংযুক্তি শীঘ্রই আসছে'),
                    )),
                    tooltip: 'ফাইল সংযুক্ত করুন',
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _msgController,
                        maxLines: 4,
                        minLines: 1,
                        style: const TextStyle(fontSize: 14),
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'বার্তা লিখুন...',
                          hintStyle: TextStyle(color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00A651),
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context, String name) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _optionRow(Icons.person, 'প্রোফাইল দেখুন', () {}),
            _optionRow(Icons.notifications_off, 'নোটিফিকেশন বন্ধ', () {}),
            _optionRow(Icons.block, 'ব্লক করুন', () {}),
            _optionRow(Icons.delete, 'চ্যাট মুছুন', () {},
                color: Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _optionRow(IconData icon, String label, VoidCallback onTap,
      {Color color = Colors.black87}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title:
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}

// ── Message bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.msg, required this.contactColor});

  final _Message msg;
  final Color contactColor;

  @override
  Widget build(BuildContext context) {
    final isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 8,
          left: isMe ? 56 : 0,
          right: isMe ? 0 : 56,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF00A651) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft:
                isMe ? const Radius.circular(18) : const Radius.circular(4),
            bottomRight:
                isMe ? const Radius.circular(4) : const Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  msg.time,
                  style: TextStyle(
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.7)
                        : Colors.grey.shade400,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _statusIcon(msg.status),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusIcon(_MsgStatus status) {
    switch (status) {
      case _MsgStatus.sent:
        return const Icon(Icons.check, size: 12, color: Colors.white70);
      case _MsgStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: Colors.white70);
      case _MsgStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Color(0xFF93C5FD));
    }
  }
}
