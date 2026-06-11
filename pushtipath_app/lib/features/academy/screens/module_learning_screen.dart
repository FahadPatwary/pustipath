import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/features/academy/data/learning_module_data.dart';
import 'package:pushtipath_app/services/academy_service.dart';
import 'package:pushtipath_app/services/content_service.dart';

class ModuleLearningScreen extends StatelessWidget {
  const ModuleLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Stream modules from Firestore (`educational_modules`, authored on the web
    // admin). Falls back to the bundled modules until the first snapshot or if
    // the collection is empty/unavailable.
    return StreamBuilder<List<ModuleData>>(
      stream: ContentService.modulesStream(),
      builder: (context, snapshot) {
        final modules = (snapshot.hasData && snapshot.data!.isNotEmpty)
            ? snapshot.data!
            : kLearningModules;
        return _buildContent(context, modules);
      },
    );
  }

  Widget _buildContent(BuildContext context, List<ModuleData> modules) {
    final academy = context.watch<AcademyService>();
    final g = academy.gamification;

    final totalLessons =
        modules.fold(0, (s, m) => s + m.lessons.length);
    final doneLessons = g?.completedLessons.length ?? 0;
    final overallProgress =
        totalLessons > 0 ? doneLessons / totalLessons : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        slivers: [
          // ── Hero SliverAppBar ───────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: const Color(0xFF16A34A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF16A34A), Color(0xFF059669)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -20,
                      bottom: -40,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text(
                            'শিক্ষামূলক মডিউল',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'গর্ভবতী নারী ও শিশুর পরিচর্যা নির্দেশিকা',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Overall progress bar
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: overallProgress,
                                    minHeight: 8,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.3),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '$doneLessons/$totalLessons পাঠ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              title: const Text(
                'শিক্ষামূলক মডিউল',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              collapseMode: CollapseMode.parallax,
            ),
          ),

          // ── Stats row ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  _StatChip(
                    icon: Icons.star_rounded,
                    label: '${g?.totalXp ?? 0} XP',
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    icon: Icons.local_fire_department,
                    label: '${g?.currentStreak ?? 0} দিন',
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    icon: Icons.workspace_premium,
                    label: '${g?.completedModules.length ?? 0} মডিউল',
                    color: const Color(0xFF16A34A),
                  ),
                ],
              ),
            ),
          ),

          // ── Module cards ─────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ModuleCard(
                    module: modules[i],
                    completedLessons: g?.completedLessons ?? [],
                    moduleCompleted:
                        g?.completedModules.contains(modules[i].id) ??
                            false,
                  ),
                ),
                childCount: modules.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat chip ─────────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Module card ───────────────────────────────────────────────────────────────

class _ModuleCard extends StatefulWidget {
  const _ModuleCard({
    required this.module,
    required this.completedLessons,
    required this.moduleCompleted,
  });

  final ModuleData module;
  final List<String> completedLessons;
  final bool moduleCompleted;

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _ctrl;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 280),
      vsync: this,
    );
    _expandAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final doneCount = m.lessons
        .where((l) => widget.completedLessons.contains(l.id))
        .length;
    final moduleProgress =
        m.lessons.isEmpty ? 0.0 : doneCount / m.lessons.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _expanded
              ? m.color.withValues(alpha: 0.5)
              : Colors.grey.shade200,
          width: _expanded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: m.color.withValues(alpha: _expanded ? 0.1 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Module icon with gradient background
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          m.color,
                          m.color.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: m.color.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(m.icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'মডিউল ${m.id}',
                              style: TextStyle(
                                color: m.color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            if (widget.moduleCompleted) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: m.color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '✓ সম্পন্ন',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          m.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Mini progress bar
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: moduleProgress,
                                  minHeight: 5,
                                  backgroundColor:
                                      m.color.withValues(alpha: 0.12),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(m.color),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$doneCount/${m.lessons.length}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 280),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: m.color,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Lessons ──────────────────────────────────────────────────────
          SizeTransition(
            sizeFactor: _expandAnim,
            child: Column(
              children: [
                Divider(
                  height: 1,
                  color: m.color.withValues(alpha: 0.12),
                  indent: 16,
                  endIndent: 16,
                ),
                ...m.lessons.map((lesson) {
                  final done =
                      widget.completedLessons.contains(lesson.id);
                  return _LessonTile(
                    lesson: lesson,
                    moduleColor: m.color,
                    isDone: done,
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Lesson tile ───────────────────────────────────────────────────────────────

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.moduleColor,
    required this.isDone,
  });

  final LessonData lesson;
  final Color moduleColor;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        '/lesson_content',
        arguments: {'lesson': lesson, 'moduleColor': moduleColor},
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Lesson icon / done check
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDone
                    ? moduleColor
                    : moduleColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: isDone
                    ? [
                        BoxShadow(
                          color: moduleColor.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20)
                    : Text(
                        lesson.id,
                        style: TextStyle(
                          color: moduleColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color:
                          isDone ? Colors.grey.shade500 : Colors.black87,
                      height: 1.3,
                      decoration:
                          isDone ? TextDecoration.lineThrough : null,
                      decorationColor: Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.quiz_outlined,
                          size: 11, color: Colors.grey.shade400),
                      const SizedBox(width: 3),
                      Text(
                        '${lesson.questions.length} টি প্রশ্ন',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.bolt_rounded,
                          size: 11, color: Colors.amber.shade600),
                      const SizedBox(width: 2),
                      Text(
                        '${lesson.questions.length * 10 + 20} XP',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.amber.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (isDone)
              Icon(Icons.verified_rounded,
                  color: moduleColor, size: 18)
            else
              Icon(Icons.chevron_right_rounded,
                  color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }
}
