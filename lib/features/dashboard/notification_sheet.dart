import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/notification_providers.dart';

/// Menampilkan bottom sheet daftar notifikasi dan peringatan.
Future<void> showNotificationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext context) => const _NotificationSheetContent(),
  );
}

class _NotificationSheetContent extends ConsumerWidget {
  const _NotificationSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<AppNotificationItem> notifications =
        ref.watch(appNotificationsProvider);
    final Set<String> readIds = ref.watch(readNotificationsProvider);
    final int unreadCount = ref.watch(unreadNotificationsCountProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: unreadCount > 0
                        ? AppColors.primarySoft
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    unreadCount > 0
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_none_rounded,
                    size: 20,
                    color: unreadCount > 0
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Notifikasi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$unreadCount baru',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notifications.isEmpty
                            ? 'Semua aman terkontrol'
                            : '$unreadCount belum dibaca dari ${notifications.length} peringatan',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (unreadCount > 0)
                  TextButton(
                    onPressed: () {
                      ref
                          .read(readNotificationsProvider.notifier)
                          .markAllAsRead(notifications.map((n) => n.id));
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Tandai dibaca'),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content List
          Flexible(
            child: notifications.isEmpty
                ? const SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                    child: EmptyState(
                      icon: Icons.check_circle_outline_rounded,
                      title: 'Tidak ada notifikasi',
                      message:
                          'Semua saldo akun dan pemakaian budget kamu saat ini dalam kondisi aman dan terkontrol.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final AppNotificationItem item = notifications[index];
                      final bool isRead = readIds.contains(item.id);

                      return _NotificationCard(
                        item: item,
                        isRead: isRead,
                        onTap: () {
                          ref
                              .read(readNotificationsProvider.notifier)
                              .markAsRead(item.id);
                          if (item.route != null) {
                            Navigator.of(context).pop();
                            context.go(item.route!);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.isRead,
    required this.onTap,
  });

  final AppNotificationItem item;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color mainColor = switch (item.type) {
      AppNotificationType.risk => AppColors.risk,
      AppNotificationType.warning => AppColors.warning,
      AppNotificationType.info => AppColors.primary,
    };

    final Color softColor = switch (item.type) {
      AppNotificationType.risk => AppColors.riskSoft,
      AppNotificationType.warning => AppColors.warningSoft,
      AppNotificationType.info => AppColors.primarySoft,
    };

    final IconData icon = switch (item.type) {
      AppNotificationType.risk => Icons.error_outline_rounded,
      AppNotificationType.warning => Icons.warning_amber_rounded,
      AppNotificationType.info => Icons.info_outline_rounded,
    };

    return AppCard(
      color: isRead ? AppColors.surface : softColor,
      borderColor: isRead
          ? AppColors.border
          : mainColor.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: mainColor.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(icon, color: mainColor, size: 20),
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
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isRead ? FontWeight.w600 : FontWeight.w700,
                          color: isRead
                              ? AppColors.textPrimary
                              : mainColor,
                        ),
                      ),
                    ),
                    if (!isRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: mainColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.actionLabel != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        item.actionLabel!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: mainColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded,
                          size: 14, color: mainColor),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

