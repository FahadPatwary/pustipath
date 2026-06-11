import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/features/academy/data/learning_module_data.dart';
import 'package:pushtipath_app/models/user_gamification.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/content_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

const _kOptionLabels = ['ক', 'খ', 'গ', 'ঘ'];

class LessonQuizScreen extends StatefulWidget {
  const LessonQuizScreen({super.key});

  @override
  State<LessonQuizScreen> createState() => _LessonQuizScreenState();
}

class _LessonQuizScreenState extends State<LessonQuizScreen>
    with SingleTickerProviderStateMixin {
  LessonData? _lesson;
  Color _color = const Color(0xFF16A34A);
  bool _loaded = false;
  bool _fetchingQuestions = true;

  List<LessonQuestion> _questions = [];
  int _currentIndex = 0;
  int? _selectedOption;     // null = not answered yet
  bool _answered = false;
  List<int> _answers = []; // selected option per question

  bool _finished = false;
  int _correctCount = 0;
  Map<String, dynamic>? _quizResult;

  late AnimationController _xpController;
  late Animation<double> _xpAnimation;

  @override
  void initState() {
    super.initState();
    _xpController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _xpAnimation = CurvedAnimation(
      parent: _xpController,
      curve: Curves.easeOut,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _xpController.dispose();
    super.dispose();
  }

  void _init() {
    if (_loaded) return;
    _loaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _lesson = args?['lesson'] as LessonData?;
    _color = (args?['moduleColor'] as Color?) ?? const Color(0xFF16A34A);

    if (_lesson == null) {
      setState(() => _fetchingQuestions = false);
      return;
    }

    // Pre-populate with local questions, then try DB
    _questions = List.of(_lesson!.questions);
    _answers = List.filled(_questions.length, -1);

    context.read<AcademyService>().fetchLessonQuestions(_lesson!.id).then((qs) {
      if (!mounted) return;
      setState(() {
        if (qs.isNotEmpty) {
          _questions = qs;
          _answers = List.filled(qs.length, -1);
        }
        _fetchingQuestions = false;
      });
    });
  }

  void _selectOption(int optionIndex) {
    if (_answered) return;
    final correct = _questions[_currentIndex].correctIndex;
    final isCorrect = optionIndex == correct;

    setState(() {
      _selectedOption = optionIndex;
      _answered = true;
      _answers[_currentIndex] = optionIndex;
      if (isCorrect) _correctCount++;
    });

    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      final isLast = _currentIndex == _questions.length - 1;
      if (isLast) {
        _submitAndFinish();
      } else {
        setState(() {
          _currentIndex++;
          _selectedOption = null;
          _answered = false;
        });
      }
    });
  }

  Future<void> _submitAndFinish() async {
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    final lesson = _lesson;
    if (userId == null || lesson == null) {
      setState(() => _finished = true);
      return;
    }

    final moduleId = ContentService.moduleIdForLesson(lesson.id);
    final result = await context.read<AcademyService>().submitLessonQuiz(
          userId: userId,
          lessonId: lesson.id,
          moduleId: moduleId,
          selectedAnswers: _answers,
          questions: _questions,
        );

    if (!mounted) return;
    setState(() {
      _quizResult = result;
      _finished = true;
    });
    _xpController.forward();
  }

  void _resetQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _answered = false;
      _correctCount = 0;
      _answers = List.filled(_questions.length, -1);
      _finished = false;
      _quizResult = null;
    });
    _xpController.reset();
  }

  void _confirmExit() {
    if (_finished || (_currentIndex == 0 && !_answered)) {
      Navigator.pop(context);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('কুইজ ছেড়ে যাবেন?'),
        content: const Text('আপনার অগ্রগতি হারিয়ে যাবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('হ্যাঁ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;

    if (_fetchingQuestions) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black54),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('কুইজ লোড হচ্ছে...',
              style: TextStyle(color: Colors.black87, fontSize: 16)),
        ),
        body: Center(
          child: CircularProgressIndicator(color: _color),
        ),
      );
    }

    if (lesson == null || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('কুইজ পাওয়া যায়নি')),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black87),
            onPressed: _confirmExit,
          ),
          title: Text(
            _finished ? 'ফলাফল' : 'কুইজ — ${lesson.title}',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (!_finished)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(
                  '${_currentIndex + 1}/${_questions.length}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        body: _finished
            ? _buildResultView()
            : _buildQuizView(),
      ),
    );
  }

  // ─────────────────────── Quiz View (MCQ) ──────────────────────────────────

  Widget _buildQuizView() {
    final question = _questions[_currentIndex];
    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (_currentIndex + (_answered ? 1 : 0)) / _questions.length,
          backgroundColor: Colors.grey.shade200,
          color: _color,
          minHeight: 4,
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'প্রশ্ন ${_currentIndex + 1}',
                    style: TextStyle(
                      color: _color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Question card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _color.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _color.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.quiz_outlined, color: _color, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          question.question,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Options
                ...List.generate(question.options.length, (i) =>
                    _buildOptionTile(question, i)),

                // Explanation (shown after answering)
                if (_answered && question.explanation.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildExplanationCard(question.explanation),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Auto-advance hint
        if (_answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Text(
              _currentIndex < _questions.length - 1
                  ? 'পরবর্তী প্রশ্নে যাচ্ছে...'
                  : 'ফলাফল দেখা হচ্ছে...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _buildOptionTile(LessonQuestion question, int index) {
    final isSelected = _selectedOption == index;
    final correct = question.correctIndex;
    final isCorrect = index == correct;

    Color bgColor = Colors.white;
    Color borderColor = Colors.grey.shade300;
    Color textColor = Colors.black87;
    Color labelBg = Colors.grey.shade100;
    Color labelText = Colors.grey.shade700;
    IconData? trailingIcon;

    if (_answered) {
      if (isCorrect) {
        bgColor = const Color(0xFFDCFCE7);
        borderColor = const Color(0xFF16A34A);
        textColor = const Color(0xFF166534);
        labelBg = const Color(0xFF16A34A);
        labelText = Colors.white;
        trailingIcon = Icons.check_circle;
      } else if (isSelected) {
        bgColor = const Color(0xFFFEF2F2);
        borderColor = const Color(0xFFEF4444);
        textColor = const Color(0xFF991B1B);
        labelBg = const Color(0xFFEF4444);
        labelText = Colors.white;
        trailingIcon = Icons.cancel;
      }
    }

    return GestureDetector(
      onTap: _answered ? null : () => _selectOption(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            // Option letter badge
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: labelBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  _kOptionLabels[index],
                  style: TextStyle(
                    color: labelText,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                question.options[index],
                style: TextStyle(
                  fontSize: 15,
                  color: textColor,
                  fontWeight: isSelected || (_answered && isCorrect)
                      ? FontWeight.w600
                      : FontWeight.normal,
                  height: 1.4,
                ),
              ),
            ),
            if (_answered && trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(
                trailingIcon,
                color: isCorrect
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFEF4444),
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExplanationCard(String explanation) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              explanation,
              style: TextStyle(
                fontSize: 13,
                color: Colors.amber.shade900,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── Result View ──────────────────────────────────────

  Widget _buildResultView() {
    final total = _questions.length;
    final passed = _quizResult?['passed'] as bool? ??
        (_correctCount / total.clamp(1, total)) >= 0.6;
    final xpEarned = _quizResult?['xpEarned'] as int? ?? 0;
    final isPerfect = _quizResult?['isPerfect'] as bool? ?? false;
    final accentColor = passed ? _color : Colors.orange;

    final gamification =
        context.watch<AcademyService>().gamification;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Score circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: 0.1),
              border: Border.all(color: accentColor, width: 4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isPerfect
                      ? '🎉'
                      : passed
                          ? '👍'
                          : '📖',
                  style: const TextStyle(fontSize: 36),
                ),
                Text(
                  '$_correctCount/$total',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            isPerfect
                ? 'অসাধারণ! পারফেক্ট স্কোর!'
                : passed
                    ? 'চমৎকার! আপনি পাস করেছেন'
                    : 'আরেকটু চেষ্টা করুন',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            '$total টি প্রশ্নের মধ্যে $_correctCount টি সঠিক',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 20),

          // XP earned card
          if (xpEarned > 0)
            AnimatedBuilder(
              animation: _xpAnimation,
              builder: (context, anim) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.shade400,
                      Colors.amber.shade600,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 28),
                    const SizedBox(width: 10),
                    Text(
                      '+${(xpEarned * _xpAnimation.value).round()} XP অর্জিত!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Level + streak card
          if (gamification != null)
            _buildGamificationCard(gamification),

          const SizedBox(height: 16),

          // New badges earned
          if (_quizResult != null)
            _buildEarnedBadges(_quizResult!),

          const SizedBox(height: 20),

          // Per-question review
          _buildReviewList(),

          const SizedBox(height: 20),

          // Action buttons
          if (!passed)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _resetQuiz,
                icon: const Icon(Icons.refresh),
                label: const Text('আবার চেষ্টা করুন',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accentColor,
                  side: BorderSide(color: accentColor),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          if (!passed) const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context); // pop quiz
                Navigator.pop(context); // pop lesson content
              },
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              label: const Text('মডিউলে ফিরে যান',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildGamificationCard(UserGamification g) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: g.levelColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.military_tech, color: g.levelColor, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'স্তর ${g.level} — ${g.levelName}',
                      style: TextStyle(
                        color: g.levelColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Colors.deepOrange, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${g.currentStreak} দিন',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${g.totalXp} XP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              if (g.level < 5)
                Text(
                  '${g.xpForNextLevel} XP পর্যন্ত',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: g.levelProgress,
              backgroundColor: Colors.grey.shade200,
              color: g.levelColor,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarnedBadges(Map<String, dynamic> result) {
    final gamification =
        context.read<AcademyService>().gamification;
    if (gamification == null) return const SizedBox.shrink();

    final earned = gamification.badgesEarned;
    final relevantBadges =
        kBadges.where((b) => earned.contains(b.id)).take(3).toList();

    if (relevantBadges.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('অর্জিত পুরস্কার',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: relevantBadges.map((b) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: b.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: b.color.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(b.icon, color: b.color, size: 16),
                  const SizedBox(width: 6),
                  Text(b.label,
                      style: TextStyle(
                          color: b.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'প্রশ্নের পর্যালোচনা',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          ...List.generate(_questions.length, (i) {
            final q = _questions[i];
            final selected = _answers.length > i ? _answers[i] : -1;
            final isCorrect = selected == q.correctIndex;
            final statusColor =
                isCorrect ? const Color(0xFF16A34A) : Colors.orange;

            return Column(
              children: [
                if (i > 0)
                  Divider(
                      height: 1,
                      color: Colors.grey.shade100,
                      indent: 16,
                      endIndent: 16),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCorrect ? Icons.check : Icons.close,
                              color: statusColor,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              q.question,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!isCorrect) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 38),
                          child: Text(
                            'সঠিক উত্তর: ${q.options[q.correctIndex]}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
