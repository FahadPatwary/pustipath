import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/ai_assessment_result.dart';
import 'package:pushtipath_app/models/recipe_data.dart';
import 'package:pushtipath_app/services/content_service.dart';

class LocalRecipesScreen extends StatefulWidget {
  final RiskClass? suggestedFor;
  const LocalRecipesScreen({super.key, this.suggestedFor});

  @override
  State<LocalRecipesScreen> createState() => _LocalRecipesScreenState();
}

class _LocalRecipesScreenState extends State<LocalRecipesScreen> {
  late int _activeFilter;

  @override
  void initState() {
    super.initState();
    if (widget.suggestedFor == RiskClass.red ||
        widget.suggestedFor == RiskClass.yellow) {
      _activeFilter = 2; // High Protein
    } else {
      _activeFilter = 0;
    }
  }

  static const _filters = [
    ('সব', null),
    ('নিরামিষ', Icons.eco_rounded),
    ('উচ্চ প্রোটিন', Icons.bolt_rounded),
    ('ভিটামিন এ', Icons.wb_sunny_rounded),
  ];

  List<RecipeData> _applyFilters(List<RecipeData> all) {
    List<RecipeData> list = all;
    if (widget.suggestedFor != null) {
      list = list
          .where((r) => r.suitableFor.contains(widget.suggestedFor))
          .toList();
    }
    if (_activeFilter == 0) return list;
    final filterTag = _filters[_activeFilter].$1;
    return list.where((r) => r.tags.contains(filterTag)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: StreamBuilder<List<RecipeData>>(
        stream: ContentService.recipesStream(),
        builder: (context, snapshot) {
          // Fall back to bundled recipes until the first snapshot or if empty.
          final all = (snapshot.hasData && snapshot.data!.isNotEmpty)
              ? snapshot.data!
              : kFallbackRecipes;
          final filtered = _applyFilters(all);
          final loading =
              snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 130,
                pinned: true,
                backgroundColor: AppColors.primaryDark,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  title: Text(
                    widget.suggestedFor != null
                        ? 'আপনার জন্য প্রস্তাবিত খাবার'
                        : l.affordableNutritiousFood,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primaryDark, Color(0xFF00874A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('🥘',
                            style: TextStyle(
                                fontSize: 60,
                                color: Colors.white.withValues(alpha: 0.25))),
                      ),
                    ),
                  ),
                ),
              ),

              // Filter chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (i) {
                        final active = _activeFilter == i;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _activeFilter = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_filters[i].$2 != null) ...[
                                    Icon(_filters[i].$2,
                                        size: 14,
                                        color: active
                                            ? Colors.white
                                            : AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    _filters[i].$1,
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: active
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),

              if (loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('কোনো রেসিপি পাওয়া যায়নি',
                        style: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.textMuted)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _RecipeCard(recipe: filtered[i]),
                      ),
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final RecipeData recipe;
  const _RecipeCard({required this.recipe});

  Future<void> _playVideo(BuildContext context) async {
    final id = recipe.youtubeVideoId;
    if (id == null) return;
    final uri = Uri.parse('https://www.youtube.com/watch?v=$id');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ভিডিও খোলা যায়নি।')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: recipe.heroColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child:
                      Text(recipe.emoji, style: const TextStyle(fontSize: 28)),
                ),
              ),
              if (recipe.hasVideo)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        size: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
          title: Text(recipe.title,
              style: AppTextStyles.bodyMd.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                _MetaChip(
                  icon: Icons.payments_outlined,
                  label: recipe.cost,
                  color: AppColors.riskGreen,
                ),
                const SizedBox(width: 6),
                _MetaChip(
                  icon: Icons.timer_rounded,
                  label: recipe.cookTime,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                ...List.generate(
                  recipe.tagIcons.length.clamp(0, 2),
                  (i) => Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(recipe.tagIcons[i],
                        size: 14, color: recipe.heroColor),
                  ),
                ),
              ],
            ),
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video button
                if (recipe.hasVideo) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _playVideo(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.play_circle_fill,
                          color: Colors.white),
                      label: const Text('রান্নার ভিডিও দেখুন',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Ingredients
                Text('উপকরণ',
                    style: AppTextStyles.labelMd
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                ...recipe.ingredients.map((ing) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: recipe.heroColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(ing,
                                style: AppTextStyles.bodyMd.copyWith(
                                    color: AppColors.textSecondary)),
                          ),
                        ],
                      ),
                    )),

                // Instructions (detailed)
                if (recipe.instructions != null) ...[
                  const SizedBox(height: 14),
                  Text('প্রস্তুত প্রণালী',
                      style: AppTextStyles.labelMd
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: recipe.heroColor.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      recipe.instructions!,
                      style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.textPrimary, height: 1.5),
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: recipe.tags
                      .map((t) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: recipe.heroColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(t,
                                style: AppTextStyles.bodySm.copyWith(
                                    color: recipe.heroColor,
                                    fontWeight: FontWeight.w600)),
                          ))
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MetaChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Text(label,
            style: AppTextStyles.bodySm
                .copyWith(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
