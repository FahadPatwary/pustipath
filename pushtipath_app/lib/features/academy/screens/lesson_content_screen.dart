import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/features/academy/data/learning_module_data.dart';
import 'package:pushtipath_app/services/tts_service.dart';

class LessonContentScreen extends StatefulWidget {
  const LessonContentScreen({super.key});

  @override
  State<LessonContentScreen> createState() => _LessonContentScreenState();
}

class _LessonContentScreenState extends State<LessonContentScreen> {
  LessonData? _lesson;
  Color _color = const Color(0xFF16A34A);
  bool _loaded = false;
  final Set<int> _expanded = {};

  // TTS state
  bool _speakerMode = false;
  int _readingSection = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _lesson = args?['lesson'] as LessonData?;
      _color = (args?['moduleColor'] as Color?) ?? const Color(0xFF16A34A);
      if (_lesson != null) {
        _expanded.addAll(
          List.generate(_lesson!.contentSections.length, (i) => i),
        );
      }
    }
  }

  @override
  void dispose() {
    context.read<TtsService>().stop();
    super.dispose();
  }

  // ── TTS helpers ────────────────────────────────────────────────────────────

  Future<void> _readSection(int index) async {
    final lesson = _lesson;
    if (lesson == null) return;
    final tts = context.read<TtsService>();
    final (heading, body) = lesson.contentSections[index];
    setState(() => _readingSection = index);
    await tts.speak('$heading। $body');
    if (mounted) setState(() => _readingSection = -1);
  }

  Future<void> _readAll() async {
    final lesson = _lesson;
    if (lesson == null) return;
    final tts = context.read<TtsService>();
    final full = lesson.contentSections
        .map((s) => '${s.$1}। ${s.$2}')
        .join('। ');
    await tts.speak('${lesson.title}। $full');
  }

  Future<void> _toggleSpeaker() async {
    final tts = context.read<TtsService>();
    if (_speakerMode) {
      await tts.stop();
      setState(() {
        _speakerMode = false;
        _readingSection = -1;
      });
    } else {
      setState(() => _speakerMode = true);
      await _readAll();
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('পাঠ পাওয়া যায়নি')),
      );
    }

    final tts = context.watch<TtsService>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(lesson, tts),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meta chips + speaker toggle
                  Row(
                    children: [
                      _chip(
                        Icons.quiz,
                        '${lesson.questions.length} টি কুইজ',
                        _color,
                      ),
                      const SizedBox(width: 8),
                      _chip(
                        Icons.menu_book,
                        '${lesson.contentSections.length} টি বিভাগ',
                        Colors.blueGrey,
                      ),
                      const Spacer(),
                      // Speaker mode toggle
                      _SpeakerButton(
                        isActive: _speakerMode,
                        isPlaying: tts.isPlaying,
                        color: _color,
                        onTap: _toggleSpeaker,
                      ),
                    ],
                  ),

                  // Speaker mode settings card
                  if (_speakerMode) ...[
                    const SizedBox(height: 12),
                    _SpeakerControls(tts: tts, color: _color),
                  ],

                  const SizedBox(height: 20),

                  // Content sections
                  ...List.generate(lesson.contentSections.length, (i) {
                    final (heading, body) = lesson.contentSections[i];
                    final isOpen = _expanded.contains(i);
                    final isReading = _readingSection == i;
                    return _SectionCard(
                      index: i,
                      heading: heading,
                      body: body,
                      isOpen: isOpen,
                      accentColor: _color,
                      isReading: isReading,
                      speakerMode: _speakerMode,
                      onToggle: () => setState(() {
                        if (isOpen) {
                          _expanded.remove(i);
                        } else {
                          _expanded.add(i);
                        }
                      }),
                      onSpeak: () => _readSection(i),
                      onStopSpeak: () {
                        context.read<TtsService>().stop();
                        setState(() => _readingSection = -1);
                      },
                    );
                  }),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildStartQuizBar(context, lesson),
    );
  }

  SliverAppBar _buildAppBar(LessonData lesson, TtsService tts) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: _color,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        // Mini speaker icon in collapsed appbar
        IconButton(
          icon: Icon(
            tts.isPlaying ? Icons.stop_circle : Icons.volume_up,
            color: Colors.white,
          ),
          tooltip: tts.isPlaying ? 'থামুন' : 'শুনুন',
          onPressed: _toggleSpeaker,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_color, _color.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'পাঠ ${lesson.id}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        titlePadding: EdgeInsets.zero,
      ),
      title: Text(
        lesson.title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartQuizBar(BuildContext context, LessonData lesson) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          context.read<TtsService>().stop();
          Navigator.pushNamed(
            context,
            '/lesson_quiz',
            arguments: {'lesson': lesson, 'moduleColor': _color},
          );
        },
        icon: const Icon(Icons.quiz, color: Colors.white),
        label: const Text(
          'কুইজ শুরু করুন',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _color,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

// ── Speaker toggle button ─────────────────────────────────────────────────────

class _SpeakerButton extends StatelessWidget {
  const _SpeakerButton({
    required this.isActive,
    required this.isPlaying,
    required this.color,
    required this.onTap,
  });

  final bool isActive;
  final bool isPlaying;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: isActive ? 1 : 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
              color: isActive ? Colors.white : color,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              isActive
                  ? (isPlaying ? 'থামুন' : 'শুনছে...')
                  : 'স্পিকার মোড',
              style: TextStyle(
                color: isActive ? Colors.white : color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Speaker controls card ─────────────────────────────────────────────────────

class _SpeakerControls extends StatelessWidget {
  const _SpeakerControls({required this.tts, required this.color});

  final TtsService tts;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hasError = tts.initError != null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasError
            ? Colors.red.withValues(alpha: 0.08)
            : color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError ? Colors.red.withValues(alpha: 0.3) : color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasError ? Icons.warning : Icons.settings_voice,
                color: hasError ? Colors.red : color,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                hasError ? 'সাউন্ড ত্রুটি' : 'কণ্ঠস্বর সেটিংস',
                style: TextStyle(
                  color: hasError ? Colors.red : color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (hasError) ...[
            Text(
              tts.initError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
          ] else ...[
            // Speed control
            Row(
            children: [
              Text(
                'গতি:',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              Expanded(
                child: Slider(
                  value: tts.speechRate,
                  min: 0.2,
                  max: 0.9,
                  divisions: 7,
                  activeColor: color,
                  label: _speedLabel(tts.speechRate),
                  onChanged: (v) => tts.setSpeechRate(v),
                ),
              ),
              Text(
                _speedLabel(tts.speechRate),
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
          // Pitch control
          Row(
            children: [
              Text(
                'পিচ:',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              Expanded(
                child: Slider(
                  value: tts.pitch,
                  min: 0.5,
                  max: 1.5,
                  divisions: 10,
                  activeColor: color,
                  label: tts.pitch.toStringAsFixed(1),
                  onChanged: (v) => tts.setPitch(v),
                ),
              ),
              Text(
                tts.pitch.toStringAsFixed(1),
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
          // Play/pause row
          if (tts.isPlaying || tts.isPaused)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(
                    tts.isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: color,
                    size: 32,
                  ),
                  onPressed: () =>
                      tts.isPlaying ? tts.pause() : tts.resume(),
                ),
                IconButton(
                  icon: Icon(Icons.stop_circle, color: Colors.red, size: 32),
                  onPressed: () => tts.stop(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _speedLabel(double rate) {
    if (rate <= 0.25) return 'ধীর';
    if (rate <= 0.45) return 'স্বাভাবিক';
    if (rate <= 0.65) return 'দ্রুত';
    return 'খুব দ্রুত';
  }
}

// ── Section card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final int index;
  final String heading;
  final String body;
  final bool isOpen;
  final Color accentColor;
  final bool isReading;
  final bool speakerMode;
  final VoidCallback onToggle;
  final VoidCallback onSpeak;
  final VoidCallback onStopSpeak;

  const _SectionCard({
    required this.index,
    required this.heading,
    required this.body,
    required this.isOpen,
    required this.accentColor,
    required this.isReading,
    required this.speakerMode,
    required this.onToggle,
    required this.onSpeak,
    required this.onStopSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            color: isReading ? Colors.orange : accentColor,
            width: isReading ? 5 : 4,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: isReading
                ? Colors.orange.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(16),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: (isReading ? Colors.orange : accentColor)
                          .withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isReading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.orange,
                              ),
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      heading,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Speaker button per section
                  if (speakerMode)
                    GestureDetector(
                      onTap: isReading ? onStopSpeak : onSpeak,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isReading
                              ? Colors.orange.withValues(alpha: 0.1)
                              : accentColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isReading ? Icons.stop : Icons.play_arrow,
                          color: isReading ? Colors.orange : accentColor,
                          size: 16,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: accentColor,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    height: 1,
                    color: accentColor.withValues(alpha: 0.15),
                    thickness: 1,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 14,
                      color: isReading
                          ? Colors.black87
                          : Colors.black87,
                      height: 1.7,
                      backgroundColor:
                          isReading ? Colors.orange.withValues(alpha: 0.07) : null,
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
