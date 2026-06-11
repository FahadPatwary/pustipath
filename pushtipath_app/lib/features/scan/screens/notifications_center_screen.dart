import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/core/widgets/empty_state.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/notification_model.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/notification_service.dart';

class NotificationsCenterScreen extends StatefulWidget {
  const NotificationsCenterScreen({super.key});

  @override
  State<NotificationsCenterScreen> createState() =>
      _NotificationsCenterScreenState();
}

class _NotificationsCenterScreenState
    extends State<NotificationsCenterScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final userId = context.read<FirebaseAuthService>().currentUser?.id;
      if (userId != null) {
        context.read<NotificationService>().fetchNotifications(userId);
      }
    }
  }

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.alert => Icons.warning_amber_rounded,
        NotificationType.achievement => Icons.military_tech,
        NotificationType.emergency => Icons.local_hospital,
        NotificationType.info => Icons.info_outline,
        NotificationType.reminder => Icons.calendar_today,
      };

  Color _colorFor(NotificationType type) => switch (type) {
        NotificationType.alert => AppColors.amber,
        NotificationType.achievement => const Color(0xFF0D7377),
        NotificationType.emergency => AppColors.riskRed,
        NotificationType.info => const Color(0xFF1565C0),
        NotificationType.reminder => AppColors.primary,
      };

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final service = context.watch<NotificationService>();
    final notifications = service.notifications;
    final userId = context.read<FirebaseAuthService>().currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.notifications, style: AppTextStyles.titleSm),
        actions: [
          if (notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () {
                if (userId != null) {
                  context.read<NotificationService>().markAllRead(userId);
                }
              },
              child: Text(
                'সব পড়েছি',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: service.isLoading && notifications.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : notifications.isEmpty
              ? EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'কোনো বিজ্ঞপ্তি নেই',
                  subtitle: 'আপনার সকল বিজ্ঞপ্তি এখানে দেখা যাবে',
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    if (userId != null) {
                      await context
                          .read<NotificationService>()
                          .fetchNotifications(userId);
                    }
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final n = notifications[i];
                      return _notifTile(n, userId);
                    },
                  ),
                ),
    );
  }

  Widget _notifTile(NotificationModel n, String? userId) {
    final color = _colorFor(n.type);
    final icon = _iconFor(n.type);
    final title = n.title('bn').isNotEmpty ? n.title('bn') : n.title('en');
    final body = n.body('bn').isNotEmpty ? n.body('bn') : n.body('en');

    return Dismissible(
      key: Key(n.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.done_all, color: Colors.red),
      ),
      onDismissed: (_) {
        if (userId != null) {
          context.read<NotificationService>().markAsRead(n.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.isRead ? AppColors.surfaceCard : color.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: n.isRead
                ? AppColors.borderLight
                : color.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Color-coded left border line
            Container(
              width: 3,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title.isNotEmpty ? title : _defaultTitle(n.type),
                          style: AppTextStyles.labelMd.copyWith(
                            fontWeight:
                                n.isRead ? FontWeight.w500 : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        _timeAgo(n.createdAt),
                        style: AppTextStyles.bodySm,
                      ),
                    ],
                  ),
                  if (body.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.textSecondary, height: 1.4),
                    ),
                  ],
                  if (!n.isRead)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _defaultTitle(NotificationType type) => switch (type) {
        NotificationType.alert => 'সতর্কতা',
        NotificationType.achievement => 'অর্জন',
        NotificationType.emergency => 'জরুরি',
        NotificationType.info => 'তথ্য',
        NotificationType.reminder => 'স্মরণিকা',
      };

}
