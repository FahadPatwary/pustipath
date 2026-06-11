import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:pushtipath_app/config/ai_config.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/services/tts_service.dart';

class AiChatbotScreen extends StatefulWidget {
  const AiChatbotScreen({super.key});

  @override
  State<AiChatbotScreen> createState() => _AiChatbotScreenState();
}

class _AiChatbotScreenState extends State<AiChatbotScreen> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();

  static const _welcomeText =
      'আমি PushtiPath AI। আপনার শিশুর পুষ্টি ও স্বাস্থ্য নিয়ে যেকোনো প্রশ্ন করুন।\n\nযেমন: "আমার ৬ মাসের শিশুকে কী খাওয়াবো?"';

  final List<_ChatMsg> _messages = [
    const _ChatMsg(text: _welcomeText, isUser: false, isWelcome: true),
  ];
  bool _isLoading = false;

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    _controller.clear();

    // Stop any ongoing speech when user sends a new message
    context.read<TtsService>().stop();

    setState(() {
      _messages.add(_ChatMsg(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final history = _messages
          .where((m) => !m.isWelcome)
          .map((m) => {
                'role': m.isUser ? 'user' : 'assistant',
                'content': m.text
              })
          .toList();

      final response = await http
          .post(
            Uri.parse(AiConfig.chatCompletionsUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${AiConfig.agentSecretKey}',
            },
            body: jsonEncode({'messages': history}),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode == 200) {
        final bodyStr = utf8.decode(response.bodyBytes).trim();
        dynamic data;
        try {
          data = jsonDecode(bodyStr);
        } catch (_) {
          data = bodyStr;
        }
        final reply = _cleanReply(_extractReply(data));
        setState(() {
          _messages.add(_ChatMsg(text: reply, isUser: false));
        });
      } else {
        debugPrint('AI Chat Error (${response.statusCode}): ${response.body}');
        setState(() {
          _messages.add(_ChatMsg(
            text: 'সার্ভার সমস্যা (${response.statusCode})। একটু পরে আবার চেষ্টা করুন।',
            isUser: false,
          ));
        });
      }
    } on Exception {
      setState(() {
        _messages.add(const _ChatMsg(
          text: 'ইন্টারনেট সংযোগ পরীক্ষা করুন অথবা পরে আবার চেষ্টা করুন।',
          isUser: false,
        ));
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  /// Strips Markdown formatting from the AI reply so it (1) doesn't show raw
  /// symbols like ** in the chat bubble and (2) isn't read aloud by TTS as
  /// "তারা চিহ্ন" (star symbol). Keeps the text and line breaks intact.
  String _cleanReply(String s) {
    var t = s;
    t = t.replaceAll(RegExp(r'\*+'), '');                 // bold/italic asterisks
    t = t.replaceAll('__', '');                           // underscore bold
    t = t.replaceAll('`', '');                            // inline-code backticks
    t = t.replaceAll(RegExp(r'^\s{0,3}#{1,6}\s+', multiLine: true), ''); // # headings
    t = t.replaceAll(RegExp(r'^\s*[-•]\s+', multiLine: true), '• '); // list markers → clean bullet
    t = t.replaceAll(RegExp(r'\n{3,}'), '\n\n');          // tidy blank lines
    return t.trim();
  }

  String _extractReply(dynamic raw) {
    try {
      if (raw is String) {
        final trimmed = raw.trim();
        if (trimmed.isNotEmpty) return trimmed;
      }

      if (raw is! Map) return 'দুঃখিত, উত্তর পাওয়া যায়নি।';
      final data = Map<String, dynamic>.from(raw);

      final directMsg = data['message'];
      if (directMsg is Map) {
        final content = directMsg['content'];
        if (content is String && content.isNotEmpty) return content;
        if (content is List && content.isNotEmpty) {
          final text = content[0]['text'];
          if (text is String && text.isNotEmpty) return text;
        }
      }
      if (directMsg is String && directMsg.isNotEmpty) return directMsg;

      final choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final first = choices[0];
        if (first is Map) {
          final msg = first['message'];
          if (msg is Map) {
            final content = msg['content'];
            if (content is String && content.isNotEmpty) return content;
          }
          final text = first['text'];
          if (text is String && text.isNotEmpty) return text;
          final delta = first['delta'];
          if (delta is Map) {
            final content = delta['content'];
            if (content is String && content.isNotEmpty) return content;
          }
        }
      }

      final content = data['content'];
      if (content is List && content.isNotEmpty) {
        final text = content[0]['text'];
        if (text is String && text.isNotEmpty) return text;
      }
      if (content is String && content.isNotEmpty) return content;

      for (final key in ['text', 'response', 'reply', 'answer', 'output']) {
        final val = data[key];
        if (val is String && val.isNotEmpty) return val;
      }
    } catch (_) {}
    return 'দুঃখিত, উত্তর পাওয়া যায়নি।';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    // Stop TTS when leaving the screen
    context.read<TtsService>().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              child: const Icon(Icons.smart_toy_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PushtiPath AI',
                    style: AppTextStyles.titleSm.copyWith(color: Colors.white)),
                Text('পুষ্টি সহায়ক',
                    style:
                        AppTextStyles.bodySm.copyWith(color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          // Global stop button — visible while TTS is playing
          Consumer<TtsService>(
            builder: (_, tts, __) => tts.isPlaying
                ? IconButton(
                    icon: const Icon(Icons.volume_off_rounded),
                    tooltip: 'পড়া বন্ধ করুন',
                    onPressed: tts.stop,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          _QuickQuestions(onSelect: (q) {
            _controller.text = q;
            _send();
          }),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == _messages.length) return const _TypingIndicator();
                return _Bubble(msg: _messages[i]);
              },
            ),
          ),
          _InputBar(
            controller: _controller,
            isLoading: _isLoading,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

// ── Data model ────────────────────────────────────────────────────────────────

class _ChatMsg {
  final String text;
  final bool isUser;
  final bool isWelcome;
  const _ChatMsg({
    required this.text,
    required this.isUser,
    this.isWelcome = false,
  });
}

// ── Chat bubble ───────────────────────────────────────────────────────────────

class _Bubble extends StatelessWidget {
  final _ChatMsg msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.isUser;
    final tts = context.watch<TtsService>();
    final isSpeakingThis = tts.isPlaying && tts.currentText == msg.text;
    final isOtherSpeaking = tts.isPlaying && !isSpeakingThis;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78),
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : AppColors.surfaceCard,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: isUser ? Colors.white : AppColors.textPrimary,
                fontSize: 14.5,
                height: 1.5,
              ),
            ),
          ),

          // Speak button — only for bot messages
          if (!isUser)
            _SpeakButton(
              text: msg.text,
              isSpeakingThis: isSpeakingThis,
              isOtherSpeaking: isOtherSpeaking,
            ),

          if (isUser) const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ── Speak button ──────────────────────────────────────────────────────────────

class _SpeakButton extends StatelessWidget {
  final String text;
  final bool isSpeakingThis;
  final bool isOtherSpeaking;

  const _SpeakButton({
    required this.text,
    required this.isSpeakingThis,
    required this.isOtherSpeaking,
  });

  @override
  Widget build(BuildContext context) {
    final tts = context.read<TtsService>();

    final Color iconColor = isSpeakingThis
        ? AppColors.primary
        : isOtherSpeaking
            ? AppColors.borderLight
            : AppColors.textMuted;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6, left: 2),
      child: GestureDetector(
        onTap: isOtherSpeaking
            ? null
            : () {
                if (isSpeakingThis) {
                  tts.stop();
                } else {
                  tts.speak(text);
                }
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isSpeakingThis
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSpeakingThis
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.borderLight,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pulsing icon when speaking
              isSpeakingThis
                  ? _PulsingIcon(icon: Icons.stop_rounded, color: AppColors.primary)
                  : Icon(Icons.volume_up_rounded, size: 14, color: iconColor),
              const SizedBox(width: 5),
              Text(
                isSpeakingThis ? 'থামুন' : 'শুনুন',
                style: AppTextStyles.bodySm.copyWith(
                  fontSize: 11,
                  color: iconColor,
                  fontWeight:
                      isSpeakingThis ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pulsing icon (shown while TTS is active) ──────────────────────────────────

class _PulsingIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  const _PulsingIcon({required this.icon, required this.color});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _scale = Tween(begin: 0.85, end: 1.15).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(widget.icon, size: 14, color: widget.color),
    );
  }
}

// ── Typing indicator ──────────────────────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _Dot(delay: i * 200)),
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 1.0).animate(CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0, 1, curve: Curves.easeInOut)));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
            color: AppColors.primary, shape: BoxShape.circle),
      ),
    );
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;

  const _InputBar(
      {required this.controller,
      required this.isLoading,
      required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'প্রশ্ন করুন...',
                  filled: true,
                  fillColor: AppColors.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isLoading
                  ? const SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: onSend,
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(Icons.send, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quick question chips ───────────────────────────────────────────────────────

class _QuickQuestions extends StatelessWidget {
  final void Function(String) onSelect;
  const _QuickQuestions({required this.onSelect});

  static const _questions = [
    'আমার ৬ মাসের শিশুকে কী খাওয়াবো?',
    'শিশুর ওজন কম হলে কী করবো?',
    'গর্ভাবস্থায় কী খাবার খাওয়া ভালো?',
    'বুকের দুধ বাড়ানোর উপায় কী?',
    'শিশুর পরিপূরক খাবার কী?',
    'শিশুর রক্তস্বল্পতা দূর করার উপায় কি?',
    'ডায়রিয়া হলে শিশুকে কি খাওয়াবো?',
    'শিশুকে কতক্ষণ রোদে রাখা উচিত?',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _questions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) => ActionChip(
          label: Text(_questions[i],
              style: const TextStyle(fontSize: 12, color: AppColors.primary)),
          backgroundColor: AppColors.primary50,
          side: const BorderSide(color: AppColors.primary, width: 0.5),
          onPressed: () => onSelect(_questions[i]),
        ),
      ),
    );
  }
}
