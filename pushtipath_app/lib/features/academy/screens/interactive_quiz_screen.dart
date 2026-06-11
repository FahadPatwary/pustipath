import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/educational_video.dart';
import 'package:pushtipath_app/models/quiz.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';

class InteractiveQuizScreen extends StatefulWidget {
  const InteractiveQuizScreen({super.key});

  @override
  State<InteractiveQuizScreen> createState() => _InteractiveQuizScreenState();
}

class _InteractiveQuizScreenState extends State<InteractiveQuizScreen> {
  bool _argsLoaded = false;
  String? _videoId;
  EducationalVideo? _video;

  List<Quiz> _questions = [];
  bool _loadingQuiz = false;

  int _currentIndex = 0;
  final List<int> _selectedAnswers = [];
  bool _answered = false;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _videoId = args?['video_id'] as String?;
      _video = args?['video'] as EducationalVideo?;
      if (_videoId != null) _loadQuiz(_videoId!);
    }
  }

  Future<void> _loadQuiz(String videoId) async {
    setState(() => _loadingQuiz = true);
    final questions =
        await context.read<AcademyService>().fetchQuizzes(videoId);
    if (mounted) {
      setState(() {
        _questions = questions;
        _selectedAnswers.clear();
        _loadingQuiz = false;
      });
    }
  }

  void _select(int index) {
    if (_answered) return;
    setState(() {
      if (_selectedAnswers.length > _currentIndex) {
        _selectedAnswers[_currentIndex] = index;
      } else {
        while (_selectedAnswers.length < _currentIndex) {
          _selectedAnswers.add(-1);
        }
        _selectedAnswers.add(index);
      }
      _answered = true;
    });
  }

  Future<void> _next() async {
    if (!_answered) return;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = _selectedAnswers.length > _currentIndex;
      });
      return;
    }

    // Final question — submit
    final userId = context.read<FirebaseAuthService>().currentUser?.id;
    if (userId == null || _videoId == null) {
      Navigator.pushNamed(context, '/quiz_results', arguments: {
        'correct': 0,
        'total': _questions.length,
        'score': 0.0,
        'passed': false,
        'xp_earned': 0,
      });
      return;
    }

    setState(() => _submitting = true);
    final result = await context.read<AcademyService>().submitQuiz(
      userId: userId,
      videoId: _videoId!,
      selectedAnswers: _selectedAnswers,
      questions: _questions,
    );

    if (mounted) {
      setState(() => _submitting = false);
      Navigator.pushNamed(context, '/quiz_results', arguments: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (_loadingQuiz) {
      return Scaffold(
        backgroundColor: const Color(0xFFFCFBF7),
        appBar: AppBar(
          title: Text(l.quiz,
              style: GoogleFonts.hindSiliguri(
                  color: Colors.black87, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF00A651)),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFFCFBF7),
        appBar: AppBar(
          title: Text(l.quiz,
              style: GoogleFonts.hindSiliguri(
                  color: Colors.black87, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'এই পাঠের জন্য কোনো প্রশ্ন নেই',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A651),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ফিরে যান',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final selectedForCurrent = _selectedAnswers.length > _currentIndex
        ? _selectedAnswers[_currentIndex]
        : -1;
    final total = _questions.length;
    final progressFraction = ((_currentIndex + 1) / total).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBF7),
      appBar: AppBar(
        title: Text(
          l.quiz,
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'প্রশ্ন ${_currentIndex + 1}',
                        style: GoogleFonts.hindSiliguri(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${_currentIndex + 1}/$total',
                        style: GoogleFonts.hindSiliguri(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF00A651),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progressFraction,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF00A651),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Video title chip
                    if (_video != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF00A651).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _video!.titleBn,
                          style: const TextStyle(
                            color: Color(0xFF00A651),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Question
                    Text(
                      question.questionBn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Options
                    ...question.optionsBn.asMap().entries.map((entry) {
                      final i = entry.key;
                      final text = entry.value;
                      final letters = ['ক', 'খ', 'গ', 'ঘ'];
                      final letter = i < letters.length ? letters[i] : '${i + 1}';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildOption(
                          i,
                          letter,
                          text,
                          selectedForCurrent,
                          question.correctOptionIndex,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Bottom action
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton.icon(
                onPressed: _answered && !_submitting ? _next : null,
                icon: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _currentIndex < _questions.length - 1
                            ? l.nextQuestion
                            : 'ফলাফল দেখুন',
                        style: GoogleFonts.hindSiliguri(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                label: _submitting
                    ? const SizedBox.shrink()
                    : const Icon(Icons.arrow_forward, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _answered ? const Color(0xFF00A651) : Colors.grey,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: _answered ? 4 : 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    int index,
    String letter,
    String text,
    int selectedIndex,
    int correctIndex,
  ) {
    final isSelected = selectedIndex == index;
    final isCorrect = index == correctIndex;
    final showResult = _answered;

    Color borderColor = Colors.grey.shade200;
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;
    Widget leading;

    if (showResult && isSelected && isCorrect) {
      borderColor = const Color(0xFF00A651);
      bgColor = const Color(0xFF00A651).withValues(alpha: 0.08);
      textColor = const Color(0xFF00A651);
      leading = const Icon(Icons.check, color: Colors.white, size: 24);
    } else if (showResult && isSelected && !isCorrect) {
      borderColor = Colors.red;
      bgColor = Colors.red.withValues(alpha: 0.08);
      textColor = Colors.red;
      leading = const Icon(Icons.close, color: Colors.white, size: 24);
    } else if (showResult && isCorrect) {
      borderColor = const Color(0xFF00A651).withValues(alpha: 0.5);
      bgColor = const Color(0xFF00A651).withValues(alpha: 0.05);
      textColor = const Color(0xFF00A651);
      leading = Text(
        letter,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
        ),
      );
    } else if (isSelected) {
      borderColor = const Color(0xFF00A651).withValues(alpha: 0.5);
      leading = Text(
        letter,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00A651),
        ),
      );
    } else {
      leading = Text(
        letter,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
        ),
      );
    }

    final circleColor = showResult && isSelected
        ? (isCorrect ? const Color(0xFF00A651) : Colors.red)
        : (isSelected ? const Color(0xFF00A651) : Colors.grey.shade100);

    return GestureDetector(
      onTap: () => _select(index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: Center(child: leading),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            if (showResult && isSelected && isCorrect)
              const Icon(
                Icons.sentiment_very_satisfied,
                color: Color(0xFF00A651),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}
